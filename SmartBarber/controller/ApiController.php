<?php
// API JSON do SmartBarber. Rotas: index.php?url=api/<recurso>[&id=N]
// Autenticação: login devolve access_token; depois envie  Authorization: Bearer <token>
class ApiController extends Controller
{
    // ---------- utilidades ----------

    private function responder(int $status, ?array $corpo = null, array $cabecalhos = []): void
    {
        http_response_code($status);
        foreach ($cabecalhos as $c) {
            header($c);
        }
        if ($corpo !== null) {
            header('Content-Type: application/json; charset=utf-8');
            echo json_encode($corpo, JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    private function erro(int $status, string $codigo, string $mensagem, array $detalhes = []): void
    {
        $erro = ['code' => $codigo, 'message' => $mensagem];
        if ($detalhes) {
            $erro['details'] = $detalhes;
        }
        $this->responder($status, ['error' => $erro]);
    }

    // Corpo da requisição em JSON
    private function entrada(): array
    {
        $corpo = json_decode(file_get_contents('php://input'), true);
        return is_array($corpo) ? $corpo : [];
    }

    // Confere o token Bearer e devolve os dados do usuário (401 se não tiver ou for inválido)
    private function usuarioDoToken(): array
    {
        $cabecalhos = function_exists('getallheaders') ? array_change_key_case(getallheaders(), CASE_LOWER) : [];
        $valor = $_SERVER['HTTP_AUTHORIZATION'] ?? ($cabecalhos['authorization'] ?? '');

        $dados = null;
        if (preg_match('/^Bearer\s+(.+)$/i', $valor, $m)) {
            $dados = Token::validar(trim($m[1]));
        }
        if (!$dados) {
            $this->erro(401, 'unauthorized', 'Token ausente, inválido ou expirado.');
        }
        return $dados;
    }

    private function exigirPerfil(string $perfil): array
    {
        $u = $this->usuarioDoToken();
        if ($u['perfil'] !== $perfil) {
            $this->erro(403, 'forbidden', 'Seu perfil não tem acesso a este recurso.');
        }
        return $u;
    }

    private function formatarServico(array $s): array
    {
        return [
            'id'          => (int)$s['id_servico'],
            'descricao'   => $s['descricao'],
            'preco_base'  => (float)$s['preco_base'],
            'duracao_min' => (int)$s['duracao_min'],
        ];
    }

    private function servicoOuErro(int $id, int $idBarbearia): array
    {
        $s = $id ? Servico::buscar($id, $idBarbearia) : null;
        if (!$s) {
            $this->erro(404, 'not_found', 'Serviço não encontrado.');
        }
        return $this->formatarServico($s);
    }

    private function validarServico(array $d): array
    {
        $erros = [];
        if (trim((string)($d['descricao'] ?? '')) === '') {
            $erros['descricao'] = 'Informe a descrição.';
        }
        if (!is_numeric($d['preco_base'] ?? null) || $d['preco_base'] <= 0) {
            $erros['preco_base'] = 'O preço deve ser maior que zero.';
        }
        $duracao = $d['duracao_min'] ?? 30;
        if (!is_numeric($duracao) || $duracao < 5 || $duracao > 480) {
            $erros['duracao_min'] = 'A duração deve ficar entre 5 e 480 minutos.';
        }
        return $erros;
    }

    // ---------- autenticação ----------

    public function login(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            $this->erro(405, 'method_not_allowed', 'Use POST.');
        }
        $d = $this->entrada();
        $email = trim((string)($d['email'] ?? ''));
        $senha = (string)($d['senha'] ?? '');
        if ($email === '' || $senha === '') {
            $this->erro(422, 'validation_error', 'Informe e-mail e senha.',
                ['email' => 'Obrigatório', 'senha' => 'Obrigatória']);
        }

        $u = Usuario::buscarPorEmail($email);
        if (!$u || !password_verify($senha, $u['senha'])) {
            $this->erro(401, 'invalid_credentials', 'E-mail ou senha inválidos.');
        }
        if ($u['id_barbearia'] && !Barbearia::estaAtiva((int)$u['id_barbearia'])) {
            $this->erro(403, 'forbidden', 'Barbearia desativada.');
        }

        $usuario = [
            'id'           => (int)$u['id_usuario'],
            'nome'         => $u['nome'],
            'perfil'       => $u['perfil'],
            'id_barbearia' => $u['id_barbearia'] ? (int)$u['id_barbearia'] : null,
        ];
        $this->responder(200, [
            'access_token' => Token::gerar($usuario),
            'token_type'   => 'Bearer',
            'expires_in'   => 7200,
            'usuario'      => $usuario,
        ]);
    }

    // Cadastro de cliente (público)
    public function cadastro(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            $this->erro(405, 'method_not_allowed', 'Use POST.');
        }
        $d = $this->entrada();

        $erros = [];
        if (trim((string)($d['nome'] ?? '')) === '') {
            $erros['nome'] = 'Informe o nome.';
        }
        if (!filter_var((string)($d['email'] ?? ''), FILTER_VALIDATE_EMAIL)) {
            $erros['email'] = 'E-mail inválido.';
        }
        if (!validar_cpf((string)($d['cpf'] ?? ''))) {
            $erros['cpf'] = 'CPF inválido.';
        }
        if (strlen((string)($d['senha'] ?? '')) < 6) {
            $erros['senha'] = 'A senha deve ter pelo menos 6 caracteres.';
        }
        if ($erros) {
            $this->erro(422, 'validation_error', 'Dados inválidos.', $erros);
        }

        try {
            $id = Usuario::criar([
                'id_barbearia' => null,
                'nome'   => trim($d['nome']),
                'email'  => trim($d['email']),
                'cpf'    => (string)$d['cpf'],
                'senha'  => (string)$d['senha'],
                'perfil' => 'cliente',
            ]);
        } catch (PDOException $e) {
            if ($e->getCode() === '23000') {
                $this->erro(409, 'conflict', 'E-mail ou CPF já cadastrado.');
            }
            throw $e;
        }
        $this->responder(201, ['data' => ['id' => $id, 'nome' => trim($d['nome']), 'email' => trim($d['email'])]]);
    }

    // ---------- público ----------

    public function barbearias(): void
    {
        $lista = array_map(
            fn($b) => ['id' => (int)$b['id_barbearia'], 'nome_fantasia' => $b['nome_fantasia']],
            Barbearia::listarAtivas()
        );
        $this->responder(200, ['data' => $lista, 'count' => count($lista)]);
    }

    // Serviços e barbeiros de uma barbearia (para o cliente escolher)
    public function catalogo(): void
    {
        $id = (int)($_GET['barbearia'] ?? 0);
        if (!$id || !Barbearia::estaAtiva($id)) {
            $this->erro(404, 'not_found', 'Barbearia não encontrada.');
        }
        $this->responder(200, ['data' => [
            'servicos'  => array_map([$this, 'formatarServico'], Servico::listar($id)),
            'barbeiros' => array_map(
                fn($b) => ['id' => (int)$b['id_usuario'], 'nome' => $b['nome']],
                Usuario::listarBarbeiros($id)
            ),
        ]]);
    }

    // ---------- DONO: CRUD de serviços ----------

    public function servicos(): void
    {
        $u = $this->exigirPerfil('dono');
        $idBarbearia = $u['id_barbearia'];
        $id = (int)($_GET['id'] ?? 0);

        switch ($_SERVER['REQUEST_METHOD']) {
            case 'GET':
                if ($id) {
                    $this->responder(200, ['data' => $this->servicoOuErro($id, $idBarbearia)]);
                }
                $lista = array_map([$this, 'formatarServico'], Servico::listar($idBarbearia));
                $this->responder(200, ['data' => $lista, 'count' => count($lista)]);
                break;

            case 'POST':
                $d = $this->entrada();
                $erros = $this->validarServico($d);
                if ($erros) {
                    $this->erro(422, 'validation_error', 'Dados inválidos.', $erros);
                }
                $novoId = Servico::criar($idBarbearia, trim($d['descricao']), (float)$d['preco_base'], (int)($d['duracao_min'] ?? 30));
                $this->responder(201, ['data' => $this->servicoOuErro($novoId, $idBarbearia)],
                    ['Location: ' . url('api/servicos&id=' . $novoId)]);
                break;

            case 'PUT':
                if (!$id) {
                    $this->erro(400, 'bad_request', 'Informe o id do serviço (&id=).');
                }
                $this->servicoOuErro($id, $idBarbearia);
                $d = $this->entrada();
                $erros = $this->validarServico($d);
                if ($erros) {
                    $this->erro(422, 'validation_error', 'Dados inválidos.', $erros);
                }
                Servico::atualizar($id, $idBarbearia, trim($d['descricao']), (float)$d['preco_base'], (int)($d['duracao_min'] ?? 30));
                $this->responder(200, ['data' => $this->servicoOuErro($id, $idBarbearia)]);
                break;

            case 'DELETE':
                if (!$id) {
                    $this->erro(400, 'bad_request', 'Informe o id do serviço (&id=).');
                }
                $this->servicoOuErro($id, $idBarbearia);
                try {
                    Servico::excluir($id, $idBarbearia);
                } catch (PDOException $e) {
                    $this->erro(409, 'conflict', 'Este serviço já tem agendamentos e não pode ser excluído.');
                }
                $this->responder(204);
                break;

            default:
                $this->erro(405, 'method_not_allowed', 'Método não permitido.');
        }
    }

    // ---------- CLIENTE ----------

    public function horarios(): void
    {
        $this->exigirPerfil('cliente');
        $idBarbearia = (int)($_GET['barbearia'] ?? 0);
        $idServico   = (int)($_GET['servico'] ?? 0);
        $idBarbeiro  = (int)($_GET['barbeiro'] ?? 0);
        $data        = (string)($_GET['data'] ?? '');

        $erros = [];
        if (!$idBarbearia) $erros['barbearia'] = 'Obrigatório';
        if (!$idServico)   $erros['servico']   = 'Obrigatório';
        if (!$idBarbeiro)  $erros['barbeiro']  = 'Obrigatório';
        if (!data_valida($data) || $data < date('Y-m-d')) {
            $erros['data'] = 'Use AAAA-MM-DD, de hoje em diante.';
        }
        if ($erros) {
            $this->erro(422, 'validation_error', 'Parâmetros inválidos.', $erros);
        }

        $lista = Agendamento::horariosLivres($idBarbearia, $idBarbeiro, $idServico, $data);
        $this->responder(200, ['data' => $lista, 'count' => count($lista)]);
    }

    public function agendamentos(): void
    {
        $u = $this->exigirPerfil('cliente');

        switch ($_SERVER['REQUEST_METHOD']) {
            case 'GET':
                $lista = Agendamento::doCliente($u['id']);
                $this->responder(200, ['data' => $lista, 'count' => count($lista)]);
                break;

            case 'POST':
                $d = $this->entrada();
                $idBarbearia = (int)($d['barbearia'] ?? 0);
                $idServico   = (int)($d['servico'] ?? 0);
                $idBarbeiro  = (int)($d['barbeiro'] ?? 0);
                $dataHora    = (string)($d['data_hora'] ?? '');
                if (!$idBarbearia || !$idServico || !$idBarbeiro || $dataHora === '') {
                    $this->erro(422, 'validation_error', 'Informe barbearia, servico, barbeiro e data_hora.');
                }
                try {
                    if (!Barbearia::estaAtiva($idBarbearia)) {
                        throw new RuntimeException('Barbearia indisponível.');
                    }
                    Agendamento::criar($idBarbearia, $u['id'], $idBarbeiro, $idServico, $dataHora);
                } catch (RuntimeException $e) {
                    $this->erro(409, 'conflict', $e->getMessage());
                }
                $this->responder(201, ['data' => ['data_hora' => $dataHora, 'mensagem' => 'Agendamento realizado.']]);
                break;

            case 'DELETE':   // cancela o agendamento
                $id = (int)($_GET['id'] ?? 0);
                if (!$id || !Agendamento::cancelarDoCliente($id, $u['id'])) {
                    $this->erro(404, 'not_found', 'Agendamento não encontrado ou já finalizado.');
                }
                $this->responder(204);
                break;

            default:
                $this->erro(405, 'method_not_allowed', 'Método não permitido.');
        }
    }
}