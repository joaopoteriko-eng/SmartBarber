<div class="row justify-content-center">
    <div class="col-md-5">
        <div class="text-center mb-4">
            <div class="display-3" aria-hidden="true">💈</div>
            <h1 class="h2 mb-1">SmartBarber</h1>
            <p class="text-secondary mb-0">Seu horário na barbearia, com desconto nos horários vagos.</p>
        </div>

        <form method="post" action="<?= url('auth/entrar') ?>" class="card card-body">
            <?= csrf_campo() ?>
            <h2 class="h5 mb-3">Entrar</h2>
            <div class="mb-3">
                <label for="email" class="form-label">E-mail</label>
                <input type="email" id="email" name="email" class="form-control" required autocomplete="email">
            </div>
            <div class="mb-3">
                <label for="senha" class="form-label">Senha</label>
                <input type="password" id="senha" name="senha" class="form-control" required autocomplete="current-password">
            </div>
            <button type="submit" class="btn btn-dark w-100">Entrar</button>
        </form>

        <div class="text-center mt-4">
            <p class="text-secondary mb-2">Ainda não tem conta?</p>
            <div class="d-flex flex-column flex-sm-row gap-2 justify-content-center">
                <a href="<?= url('auth/cadastro') ?>" class="btn btn-outline-dark">Sou cliente</a>
                <a href="<?= url('barbearia/cadastro') ?>" class="btn btn-outline-dark">Tenho uma barbearia</a>
            </div>
        </div>
    </div>
</div>