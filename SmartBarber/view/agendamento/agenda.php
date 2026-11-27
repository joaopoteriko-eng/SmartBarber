<h1 class="h3 mb-3">Agenda</h1>

<form method="get" action="<?= BASE_URL ?>/index.php" class="row g-2 align-items-end mb-4">
    <input type="hidden" name="url" value="agendamento/agenda">
    <div class="col-auto">
        <label for="data" class="form-label">Dia</label>
        <input type="date" id="data" name="data" class="form-control" value="<?= e($data) ?>">
    </div>
    <div class="col-auto"><button type="submit" class="btn btn-dark">Filtrar</button></div>
</form>

<div class="table-responsive">
<table class="table table-striped align-middle">
    <caption class="visually-hidden">Agendamentos do dia <?= e(date('d/m/Y', strtotime($data))) ?></caption>
    <thead>
        <tr><th scope="col">Hora</th><th scope="col">Cliente</th><th scope="col">Serviço</th>
            <th scope="col">Barbeiro</th><th scope="col">Valor</th><th scope="col">Situação</th><th scope="col">Ações</th></tr>
    </thead>
    <tbody>
    <?php foreach ($agendamentos as $a): ?>
        <tr>
            <td><?= e(date('H:i', strtotime($a['data_hora_marcada']))) ?></td>
            <td><?= e($a['cliente']) ?></td>
            <td><?= e($a['servico']) ?></td>
            <td><?= e($a['barbeiro']) ?></td>
            <td><?= moeda($a['valor_final']) ?></td>
            <td><?= e(ucfirst($a['status'])) ?></td>
            <td>
                <?php if ($a['status'] === 'agendado'): ?>
                    <div class="d-flex gap-2">
                    <?php foreach (['concluido' => ['Concluir', 'success'], 'cancelado' => ['Cancelar', 'danger']] as $novo => [$rotulo, $cor]): ?>
                        <form method="post" action="<?= url('agendamento/status') ?>">
                            <?= csrf_campo() ?>
                            <input type="hidden" name="id" value="<?= e($a['id_agendamento']) ?>">
                            <input type="hidden" name="status" value="<?= $novo ?>">
                            <input type="hidden" name="data" value="<?= e($data) ?>">
                            <button type="submit" class="btn btn-sm btn-outline-<?= $cor ?>"><?= $rotulo ?></button>
                        </form>
                    <?php endforeach; ?>
                    </div>
                <?php endif; ?>
            </td>
        </tr>
    <?php endforeach; ?>
    <?php if (!$agendamentos): ?><tr><td colspan="7">Nenhum agendamento neste dia.</td></tr><?php endif; ?>
    </tbody>
</table>
</div>