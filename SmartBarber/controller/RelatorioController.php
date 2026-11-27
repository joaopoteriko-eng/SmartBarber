<?php
class RelatorioController extends Controller
{
    private function mesSelecionado(): string
    {
        $mes = $_GET['mes'] ?? '';
        return preg_match('/^\d{4}-(0[1-9]|1[0-2])$/', $mes) ? $mes : date('Y-m');
    }

    private function totais(array $linhas): array
    {
        return [
            'qtd'       => array_sum(array_column($linhas, 'qtd')),
            'bruto'     => array_sum(array_column($linhas, 'bruto')),
            'descontos' => array_sum(array_column($linhas, 'descontos')),
            'liquido'   => array_sum(array_column($linhas, 'liquido')),
        ];
    }

    public function index(): void
    {
        $u = $this->exigir(['dono']);
        $mes = $this->mesSelecionado();
        $linhas = Agendamento::resumoMensal($u['id_barbearia'], $mes);
        $this->view('relatorio/index', ['mes' => $mes, 'linhas' => $linhas, 'totais' => $this->totais($linhas)]);
    }

    public function pdf(): void
    {
        $u = $this->exigir(['dono']);
        $mes = $this->mesSelecionado();
        $linhas = Agendamento::resumoMensal($u['id_barbearia'], $mes);
        $t = $this->totais($linhas);
        $barbearia = Barbearia::buscar($u['id_barbearia']);

        $pdf = new PdfSimples();
        $pdf->titulo('Relatório financeiro mensal');
        $pdf->linha('Barbearia: ' . $barbearia['nome_fantasia']);
        $pdf->linha('Período: ' . date('m/Y', strtotime($mes . '-01')));
        $pdf->linha('Gerado em: ' . date('d/m/Y H:i'));
        $pdf->espaco();
        $pdf->linha('Resumo', 13, true);
        $pdf->linha('Atendimentos concluídos: ' . $t['qtd']);
        $pdf->linha('Receita bruta: ' . moeda($t['bruto']));
        $pdf->linha('Descontos concedidos: ' . moeda($t['descontos']));
        $pdf->linha('Receita líquida: ' . moeda($t['liquido']), 12, true);
        $pdf->espaco();
        $pdf->linha('Por serviço', 13, true);
        foreach ($linhas as $l) {
            $pdf->linha($l['descricao'], 11, true);
            $pdf->linha('   ' . $l['qtd'] . ' atendimento(s) | bruto ' . moeda($l['bruto'])
                      . ' | descontos ' . moeda($l['descontos']) . ' | líquido ' . moeda($l['liquido']), 10);
        }
        if (!$linhas) {
            $pdf->linha('Nenhum atendimento concluído neste mês.');
        }

        header('Content-Type: application/pdf');
        header('Content-Disposition: attachment; filename="relatorio-' . $mes . '.pdf"');
        echo $pdf->gerar();
    }
}