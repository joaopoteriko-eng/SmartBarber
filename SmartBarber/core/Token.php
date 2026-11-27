<?php
class Token
{
    public static function gerar(array $dados, int $validadeSeg = 7200): string
    {
        $payload = self::b64(json_encode($dados + ['exp' => time() + $validadeSeg]));
        return $payload . '.' . self::assinar($payload);
    }

    // Retorna os dados do token, ou null se for inválido ou estiver expirado
    public static function validar(string $token): ?array
    {
        $partes = explode('.', $token);
        if (count($partes) !== 2 || !hash_equals(self::assinar($partes[0]), $partes[1])) {
            return null;
        }
        $dados = json_decode(self::desb64($partes[0]), true);
        if (!is_array($dados) || ($dados['exp'] ?? 0) < time()) {
            return null;
        }
        return $dados;
    }

    private static function assinar(string $payload): string
    {
        return self::b64(hash_hmac('sha256', $payload, TOKEN_SEGREDO, true));
    }

    private static function b64(string $s): string
    {
        return rtrim(strtr(base64_encode($s), '+/', '-_'), '=');
    }

    private static function desb64(string $s): string
    {
        return base64_decode(strtr($s, '-_', '+/'));
    }
}