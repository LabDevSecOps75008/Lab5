<?php

declare(strict_types=1);

namespace FreeMobile\NetOps;

use mysqli;

/**
 * freemobile-netops-api — extrait simplifié du contrôleur principal.
 *
 * Ce fichier contient 4 problèmes de sécurité INTENTIONNELS, représentatifs
 * de ce qu'on retrouve en revue de code PHP. Votre mission : écrire les règles
 * Semgrep (policies/security.yaml) qui les détectent automatiquement.
 */
final class Api
{
    /**
     * Problème n°1 — Secret en dur dans le code source.
     * Une clé d'API committée se retrouve dans l'historique git pour toujours.
     */
    private string $apiKey = "netops_prod_a1b2c3d4e5f6a7b8c9d0e1f2";

    public function __construct(private mysqli $db)
    {
    }

    /**
     * Problème n°2 — Injection SQL.
     * L'identifiant venant de l'utilisateur est concaténé directement
     * dans la requête, sans requête préparée.
     */
    public function findRouter(string $id): ?array
    {
        $result = $this->db->query("SELECT * FROM routers WHERE id = '" . $id . "'");

        return $result->fetch_assoc() ?: null;
    }

    /**
     * Problème n°3 — Hachage faible des mots de passe.
     * md5() (comme sha1) est cassé et non adapté au stockage de secrets.
     */
    public function hashPassword(string $password): string
    {
        return md5($password);
    }

    /**
     * Problème n°4 — Injection de commande système.
     * Le hostname fourni par l'utilisateur est concaténé dans une commande shell.
     */
    public function ping(string $host): string
    {
        return (string) shell_exec("ping -c 1 " . $host);
    }
}
