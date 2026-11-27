<h1 class="h3 mb-3">Relatório financeiro mensal</h1>

<form method="get" action="<?= BASE_URL ?>/index.php" class="row g-2 align-items-end mb-4">
    <input type="hidden" name="url" value="relatorio/index">
    <div class="col-auto">
        <label for="mes" class="form-label">Mês</label>
        <input type="month" id="mes" name="mes" class="form-control" value="<?= e($mes) ?>">
    </div>
    <div class="col-auto"><button type="submit" class="btn btn-dark">Filtrar</button></div>
    <div class="col-auto">
        <a class="btn btn-outline-dark" href="<?= url('relatorio/pdf&mes=' . $mes) ?>">Baixar PDF</a>
    </div>
</form>

<div class="row g-3 mb-4">
    <div class="col-md-3"><div class="card card-body"><span>Atendimentos</span><strong class="fs-4"><?= (int)$totais['qtd'] ?></strong></div></div>
    <div class="col-md-3"><div class="card card-body"><span>Receita bruta</span><strong class="fs-4"><?= moeda($totais['bruto']) ?></strong></div></div>
    <div class="col-md-3"><div class="card card-body"><span>Descontos</span><strong class="fs-4"><?= moeda($totais['descontos']) ?></strong></div></div>
    <div class="col-md-3"><div class="card card-body"><span>Receita líquida</span><strong class="fs-4"><?= moeda($totais['liquido']) ?></strong></div></div>
</div>

<div class="table-responsive">
<table class="table table-striped">
    <caption class="visually-hidden">Resumo por serviço do mês selecionado</caption>
    <thead><tr><th scope="col">Serviço</th><th scope="col">Qtd.</th><th scope="col">Bruto</th><th scope="col">Descontos</th><th scope="col">Líquido</th></tr></thead>
    <tbody>
    <?php foreach ($linhas as $l): ?>
        <tr>
            <td><?= e($l['descricao']) ?></td><td><?= e($l['qtd']) ?></td>
            <td><?= moeda($l['bruto']) ?></td><td><?= moeda($l['descontos']) ?></td><td><?= moeda($l['liquido']) ?></td>
        </tr>
    <?php endforeach; ?>
    <?php if (!$linhas): ?><tr><td colspan="5">Nenhum atendimento concluído neste mês.</td></tr><?php endif; ?>
    </tbody>
</table>
</div>
<p class="text-muted">Somente atendimentos marcados como "concluído" entram no relatório.</p>