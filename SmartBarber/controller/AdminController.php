<?php
class AdminController extends Controller
{
    public function barbearias(): void
    {
        $this->exigir(['admin']);
        $this->view('admin/barbearias', ['barbearias' => Barbearia::listarTodas()]);
    }

    public function alternar(): void
    {
        $this->exigir(['admin']);
        $this->somentePost();
        Barbearia::alternarAtiva((int)($_POST['id_barbearia'] ?? 0));
        flash('success', 'Situação da barbearia atualizada.');
        $this->redirecionar('admin/barbearias');
    }

    // RN-03: excluir registros é permitido para administradores
    public function excluir(): void
    {
        $this->exigir(['admin']);
        $this->somentePost();
        Barbearia::excluir((int)($_POST['id_barbearia'] ?? 0));
        flash('success', 'Barbearia e todos os seus dados foram excluídos.');
        $this->redirecionar('admin/barbearias');
    }
}