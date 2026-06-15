<?php

declare(strict_types=1);

namespace FreeMobile\NetOps;

use mysqli;

/**
 * Version corrigée de src/Api.php — les 4 violations sont traitées.
 * À comparer avec l'original pour voir ce que chaque règle protège.
 */
final class Api
{
    public function __construct(private mysqli $db)
    {
    }

    // Corrigé n°2 — requête préparée (plus d'injection SQL)
    public function findRouter(string $id): ?array
    {
        $stmt = $this->db->prepare("SELECT * FROM routers WHERE id = ?");
        $stmt->bind_param("s", $id);
        $stmt->execute();

        return $stmt->get_result()->fetch_assoc() ?: null;
    }

    // Corrigé n°3 — hachage fort
    public function hashPassword(string $password): string
    {
        return password_hash($password, PASSWORD_ARGON2ID);
    }

    public function verifyPassword(string $password, string $hash): bool
    {
        return password_verify($password, $hash);
    }

    // Corrigé n°4 — argument échappé
    public function ping(string $host): string
    {
        return (string) shell_exec("ping -c 1 " . escapeshellarg($host));
    }

    // Corrigé n°1 — le secret vient de l'environnement, pas du code
    private function apiKey(): string
    {
        return getenv('NETOPS_API_KEY') ?: '';
    }
}
