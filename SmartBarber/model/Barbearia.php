<?php
class Barbearia
{
    public static function buscar(int $id): ?array
    {
        $st = Database::conectar()->prepare('SELECT * FROM barbearias WHERE id_barbearia = ?');
        $st->execute([$id]);
        return $st->fetch() ?: null;
    }

    public static function estaAtiva(int $id): bool
    {
        $st = Database::conectar()->prepare('SELECT ativa FROM barbearias WHERE id_barbearia = ?');
        $st->execute([$id]);
        return (bool)$st->fetchColumn();
    }

    public static function listarAtivas(): array
    {
        return Database::conectar()
            ->query('SELECT id_barbearia, nome_fantasia FROM barbearias WHERE ativa = 1 ORDER BY nome_fantasia')
            ->fetchAll();
    }
        public static function criarComDono(array $barbearia, array $dono): void
        {
            $pdo = Database::conectar();
            $pdo->beginTransaction();
            try {
                $st = $pdo->prepare('INSERT INTO barbearias (nome_fantasia, cnpj) VALUES (?, ?)');
                $st->execute([$barbearia['nome_fantasia'], $barbearia['cnpj']]);
                $idBarbearia = (int)$pdo->lastInsertId();
    
                $dono['id_barbearia'] = $idBarbearia;
                $dono['perfil'] = 'dono';
                Usuario::criar($dono);
    
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                throw $e;
            }
        }

        public static function listarTodas(): array
        {
            return Database::conectar()
                ->query('SELECT * FROM barbearias ORDER BY nome_fantasia')
                ->fetchAll();
        }
    
        public static function alternarAtiva(int $id): void
        {
            $st = Database::conectar()->prepare('UPDATE barbearias SET ativa = NOT ativa WHERE id_barbearia = ?');
            $st->execute([$id]);
        }
    
        // RN-03: exclusão (só o admin da plataforma chama isto) - apaga tudo da barbearia
        public static function excluir(int $id): void
        {
            $pdo = Database::conectar();
            $pdo->beginTransaction();
            try {
                $pdo->prepare('DELETE FROM agendamentos WHERE id_barbearia = ?')->execute([$id]);
                $pdo->prepare('DELETE FROM usuarios WHERE id_barbearia = ?')->execute([$id]);
                $pdo->prepare('DELETE FROM barbearias WHERE id_barbearia = ?')->execute([$id]); // serviços e regras saem em cascata
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                throw $e;
            }
        }
}