<?php
$icones = [
    'agendamento/agenda' => '📅', 'servico/index' => '✂️', 'regra/index' => '🏷️',
    'equipe/index' => '👥', 'relatorio/index' => '💰', 'agendamento/novo' => '💈',
    'agendamento/meus' => '🗓️', 'admin/barbearias' => '🏪',
];
$cards = [];
$subtitulo = '';
switch ($u['perfil']) {
    case 'dono':
        $subtitulo = 'Gerencie sua barbearia: agenda, serviços, descontos e equipe.';
        $cards = [
            ['Agenda', 'Veja e atualize os agendamentos do dia.', 'agendamento/agenda'],
            ['Serviços', 'Cadastre serviços e preços base.', 'servico/index'],
            ['Descontos', 'Defina dias e horários com desconto.', 'regra/index'],
            ['Equipe', 'Cadastre os barbeiros da barbearia.', 'equipe/index'],
            ['Relatório', 'Resumo financeiro mensal em PDF.', 'relatorio/index'],
        ];
        break;
    case 'barbeiro':
        $subtitulo = 'Acompanhe os seus atendimentos do dia.';
        $cards = [['Minha agenda', 'Seus atendimentos do dia.', 'agendamento/agenda']];
        break;
    case 'cliente':
        $subtitulo = 'Escolha seu barbeiro e garanta desconto nos horários mais vagos.';
        $cards = [
            ['Agendar horário', 'Escolha barbearia, serviço, barbeiro e horário.', 'agendamento/novo'],
            ['Meus agendamentos', 'Acompanhe ou cancele seus horários.', 'agendamento/meus'],
        ];
        break;
    case 'admin':
        $subtitulo = 'Administração da plataforma SmartBarber.';
        $cards = [['Barbearias', 'Gerencie as barbearias da plataforma.', 'admin/barbearias']];
        break;
}
?>
<section class="hero p-4 p-md-5 mb-4 rounded-4">
    <p class="hero-sub text-uppercase small mb-1">💈 SmartBarber</p>
    <h1 class="display-6 mb-2">Bem-vindo, <?= e($u['nome']) ?>!</h1>
    <p class="mb-0 text-secondary"><?= e($subtitulo) ?></p>
</section>

<div class="row g-3">
<?php foreach ($cards as [$titulo, $texto, $rota]): ?>
    <div class="col-md-4">
        <div class="card card-painel h-100">
            <div class="card-body">
                <div class="icone-card mb-2" aria-hidden="true"><?= $icones[$rota] ?? '💈' ?></div>
                <h2 class="h5 card-title"><?= e($titulo) ?></h2>
                <p class="card-text text-secondary"><?= e($texto) ?></p>
                <a href="<?= url($rota) ?>" class="btn btn-dark btn-sm stretched-link">Abrir</a>
            </div>
        </div>
    </div>
<?php endforeach; ?>
</div>