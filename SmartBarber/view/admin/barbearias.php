<h1 class="h3 mb-3">Barbearias da plataforma</h1>
<div class="table-responsive">
<table class="table table-striped align-middle">
    <caption class="visually-hidden">Barbearias cadastradas</caption>
    <thead><tr><th scope="col">Nome</th><th scope="col">CNPJ</th><th scope="col">Cadastro</th><th scope="col">Situação</th><th scope="col">Ações</th></tr></thead>
    <tbody>
    <?php foreach ($barbearias as $b): ?>
        <tr>
            <td><?= e($b['nome_fantasia']) ?></td>
            <td><?= e($b['cnpj']) ?></td>
            <td><?= e(date('d/m/Y', strtotime($b['data_cadastro']))) ?></td>
            <td><?= $b['ativa'] ? 'Ativa' : 'Desativada' ?></td>
            <td class="d-flex gap-2">
                <form method="post" action="<?= url('admin/alternar') ?>">
                    <?= csrf_campo() ?>
                    <input type="hidden" name="id_barbearia" value="<?= e($b['id_barbearia']) ?>">
                    <button type="submit" class="btn btn-sm btn-outline-secondary"><?= $b['ativa'] ? 'Desativar' : 'Ativar' ?></button>
                </form>
                <form method="post" action="<?= url('admin/excluir') ?>"
                      onsubmit="return confirm('Excluir a barbearia e TODOS os seus dados? Isso não pode ser desfeito.')">
                    <?= csrf_campo() ?>
                    <input type="hidden" name="id_barbearia" value="<?= e($b['id_barbearia']) ?>">
                    <button type="submit" class="btn btn-sm btn-outline-danger">Excluir</button>
                </form>
            </td>
        </tr>
    <?php endforeach; ?>
    <?php if (!$barbearias): ?><tr><td colspan="5">Nenhuma barbearia cadastrada.</td></tr><?php endif; ?>
    </tbody>
</table>
</div>