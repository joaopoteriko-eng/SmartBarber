<?php
class AgendamentoController extends Controller
{
    // Tela em etapas: barbearia -> serviço/barbeiro/data -> horários com desconto
    public function novo(): void
    {
        $this->exigir(['cliente']);

        $idBarbearia = (int)($_GET['barbearia'] ?? 0);
        $idServico   = (int)($_GET['servico'] ?? 0);
        $idBarbeiro  = (int)($_GET['barbeiro'] ?? 0);
        $data        = $_GET['data'] ?? '';

        $servicos = $barbeiros = [];
        $horarios = null;                                   // null = ainda não pesquisou

        if ($idBarbearia && Barbearia::estaAtiva($idBarbearia)) {
            $servicos  = Servico::listar($idBarbearia);
            $barbeiros = Usuario::listarBarbeiros($idBarbearia);
            if ($idServico && !Servico::buscar($idServico, $idBarbearia)) {
                $idServico = 0;
            }
            if ($idBarbeiro && !Usuario::barbeiroDaBarbearia($idBarbeiro, $idBarbearia)) {
                $idBarbeiro = 0;
            }
            if ($idServico && $idBarbeiro && data_valida($data) && $data >= date('Y-m-d')) {
                $horarios = Agendamento::horariosLivres($idBarbearia, $idBarbeiro, $idServico, $data);
            }
        }

        $this->view('agendamento/novo', [
            'barbearias' => Barbearia::listarAtivas(),
            'servicos'   => $servicos,
            'barbeiros'  => $barbeiros,
            'horarios'   => $horarios,
            'sel'        => compact('idBarbearia', 'idServico', 'idBarbeiro', 'data'),
        ]);
    }

    public function salvar(): void
    {
        $u = $this->exigir(['cliente']);
        $this->somentePost();

        $idBarbearia = (int)($_POST['barbearia'] ?? 0);
        $idServico   = (int)($_POST['servico'] ?? 0);
        $idBarbeiro  = (int)($_POST['barbeiro'] ?? 0);
        $dataHora    = $_POST['data_hora'] ?? '';

        try {
            if (!Barbearia::estaAtiva($idBarbearia)) {
                throw new RuntimeException('Barbearia indisponível.');
            }
            Agendamento::criar($idBarbearia, $u['id'], $idBarbeiro, $idServico, $dataHora);
            flash('success', 'Agendamento realizado! O pagamento é feito na barbearia.');
            $this->redirecionar('agendamento/meus');
        } catch (RuntimeException $e) {
            flash('danger', $e->getMessage());
            $this->redirecionar("agendamento/novo&barbearia=$idBarbearia&servico=$idServico&barbeiro=$idBarbeiro&data=" . substr($dataHora, 0, 10));
        }
    }

    public function meus(): void
    {
        $u = $this->exigir(['cliente']);
        $this->view('agendamento/meus', ['agendamentos' => Agendamento::doCliente($u['id'])]);
    }

    public function cancelar(): void
    {
        $u = $this->exigir(['cliente']);
        $this->somentePost();
        $ok = Agendamento::cancelarDoCliente((int)($_POST['id'] ?? 0), $u['id']);
        flash($ok ? 'success' : 'danger', $ok ? 'Agendamento cancelado.' : 'Não foi possível cancelar.');
        $this->redirecionar('agendamento/meus');
    }

        // ----- BARBEIRO e DONO -----

        public function agenda(): void
        {
            $u = $this->exigir(['barbeiro', 'dono']);
            $data = $_GET['data'] ?? date('Y-m-d');
            if (!data_valida($data)) {
                $data = date('Y-m-d');
            }
            $idBarbeiro = $u['perfil'] === 'barbeiro' ? $u['id'] : null;   // barbeiro só vê a própria agenda
    
            $this->view('agendamento/agenda', [
                'data'         => $data,
                'agendamentos' => Agendamento::agenda($u['id_barbearia'], $data, $idBarbeiro),
            ]);
        }
    
        public function status(): void
        {
            $u = $this->exigir(['barbeiro', 'dono']);
            $this->somentePost();
    
            $novo = $_POST['status'] ?? '';
            $data = $_POST['data'] ?? date('Y-m-d');
            if (in_array($novo, ['concluido', 'cancelado'], true)) {
                $idBarbeiro = $u['perfil'] === 'barbeiro' ? $u['id'] : null;
                $ok = Agendamento::mudarStatus((int)($_POST['id'] ?? 0), $novo, $u['id_barbearia'], $idBarbeiro);
                flash($ok ? 'success' : 'danger', $ok ? 'Agendamento atualizado.' : 'Não foi possível atualizar.');
            }
            $this->redirecionar('agendamento/agenda&data=' . $data);
        }
}