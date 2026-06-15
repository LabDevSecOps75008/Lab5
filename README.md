# Lab 5 — Policy as Code & sécurité du code PHP en CI

**Durée estimée : 1h** &nbsp;|&nbsp; **Stack : PHP 8** &nbsp;|&nbsp; **Outils : Semgrep + composer audit (épinglés via Docker)**

---

## Contexte

Le contrôleur principal de l'API `freemobile-netops-api` (PHP) arrive en revue.
Plutôt que de relire le code à l'œil à chaque PR, vous allez **encoder vos
standards de sécurité sous forme de règles automatiques**, puis les brancher
dans une pipeline CI qui **bloque** toute fusion de code dangereux.

C'est le principe du **Policy as Code** : vos règles de sécurité deviennent du
code versionné, lisible et exécutable — l'équivalent de tests unitaires, mais
appliqués à la sécurité.

Vous travaillez sur **deux fronts**, ceux qu'on retrouve dans tout projet PHP réel :

| Front | Question | Outil |
|-------|----------|-------|
| **Votre code** | « Mon code contient-il un motif dangereux ? » (SAST) | **Semgrep** |
| **Vos dépendances** | « Une lib que j'utilise a-t-elle une faille connue ? » (SCA) | **composer audit** |

> ### Pourquoi ce lab est différent (lisez ceci)
> Trois choix délibérés pour éviter les pièges de la version précédente :
> 1. **Zéro enfer de versionnage.** Tous les outils tournent dans des images
>    Docker **épinglées** (`semgrep:1.97.0`, `composer:2.8`) et les dépendances
>    PHP sont gelées dans `composer.lock`. Tout le monde exécute *exactement* la
>    même chose. Fini le « ça marche chez moi ».
> 2. **La sortie est expliquée.** Chaque scan est accompagné, plus bas, d'un
>    décodage ligne par ligne de ce que l'outil affiche.
> 3. **C'est du PHP réel.** Les vulnérabilités (injection SQL, secret en dur,
>    RCE, hash faible) sont celles que vous rencontrez en revue tous les jours.

---

## Prérequis

| Outil | Vérification | Pourquoi |
|-------|-------------|----------|
| Docker | `docker --version` | Exécute les outils en versions épinglées |
| Compte GitHub | accès onglet **Actions** | Voir la CI s'exécuter |

> **Pas de Docker ?** Voir l'encadré « Alternative sans Docker » en fin de README.
> Mais Docker est *fortement* recommandé — c'est précisément ce qui supprime les
> problèmes de version.

---

## Structure du projet

```
Lab5/
├── src/
│   └── Api.php              ← code PHP avec 4 vulnérabilités intentionnelles
├── composer.json           ← déclare une dépendance vulnérable (phpmailer 6.1.0)
├── composer.lock           ← versions gelées (reproductibilité)
├── policies/
│   └── security.yaml        ← VOS règles Semgrep (1 exemple + 3 à écrire)
├── solution/
│   ├── security.yaml        ← corrigé des règles
│   └── Api.fixed.php        ← le code PHP corrigé (pour comparaison)
├── scan.sh                 ← lance les scans en versions épinglées
├── install.sh              ← pré-télécharge les images Docker
└── .github/workflows/
    └── security.yml         ← pipeline CI (déjà fournie)
```

---

## Étape 0 — Préparer l'environnement

```bash
bash install.sh
```

Cela télécharge les images Docker épinglées. Rien n'est installé sur votre poste.

---

## Étape 1 — Premier scan du code (et apprendre à lire la sortie)

Le fichier `policies/security.yaml` ne contient pour l'instant **qu'une seule
règle** (l'exemple `weak-password-hash`). Lancez :

```bash
./scan.sh code
```

Vous devez obtenir **1 finding**. Voici la sortie, décodée :

```
   ❯❯❱ policies.weak-password-hash                ← (1) id de la règle qui a matché
          Hachage faible détecté (md5/sha1)...    ← (2) message = explication + correctif
                                                  
           46┆ return md5($password);             ← (3) fichier:ligne + extrait fautif

Ran 1 rule on 1 file: 1 finding.                  ← (4) bilan : 1 règle, 1 fichier, 1 trouvaille
```

| Repère | Signification |
|--------|---------------|
| **(1)** | `package.id` de la règle. C'est ce que vous cherchez quand vous voulez la modifier. |
| **(2)** | Le `message:` de la règle. **Une bonne règle dit quoi faire**, pas juste « c'est mal ». |
| **(3)** | Emplacement exact : `<numéro de ligne>┆ <code>`. Cliquable dans la plupart des IDE/terminaux. |
| **(4)** | Bilan. `Ran N rules` doit augmenter au fur et à mesure que vous ajoutez des règles. |

> **À retenir :** un *finding* = un endroit du code qui matche une règle.
> Sévérité `ERROR` → bloquera la CI. `WARNING`/`INFO` → informatif seulement.

---

## Étape 2 — Repérer les 3 autres vulnérabilités

Ouvrez `src/Api.php`. Les 4 problèmes sont numérotés dans les commentaires :

| # | Problème | Pourquoi c'est grave |
|---|----------|----------------------|
| 1 | **Secret en dur** (`$apiKey = "netops_prod_..."`) | La clé reste à jamais dans l'historique git, lisible par quiconque a accès au dépôt. |
| 2 | **Injection SQL** (`->query("..." . $id)`) | Un `id` du type `' OR '1'='1` lit toute la table ; `'; DROP TABLE...` la détruit. |
| 3 | **Hachage faible** (`md5($password)`) — *déjà détecté* | md5 est cassé : rainbow tables, collisions, brute-force GPU. |
| 4 | **Injection de commande** (`shell_exec("ping ... " . $host)`) | Un `host` du type `; rm -rf /` exécute des commandes arbitraires (RCE). |

---

## Étape 3 — Écrire les 3 règles manquantes

Ouvrez `policies/security.yaml`. Sous chaque bloc `TODO`, écrivez la règle.
L'en-tête du fichier rappelle l'**anatomie d'une règle** et l'**aide-mémoire des motifs** :

```yaml
# "..."   matche n'importe quelle chaîne littérale
# ...     matche n'importe quelle expression / liste d'arguments
# $VAR    métavariable : capture une expression (réutilisable dans la même règle)
```

Squelette à recopier et compléter :

```yaml
  - id: <un-identifiant-unique>
    languages: [php]
    severity: ERROR
    message: "Décrivez le risque ET le correctif."
    patterns:
      - pattern: <le motif de code à détecter>
```

Indices (déjà dans le fichier) :

- **Injection SQL** → `pattern: $OBJ->query($A . $B)`
- **Secret en dur** → `pattern-regex:` *(la regex travaille sur le texte brut ; utile quand le motif n'est pas une expression PHP propre)*
- **Injection de commande** → `pattern-either:` regroupant `shell_exec`, `exec`, `system`, `passthru`, chacun en `$A . $B`

Relancez après **chaque** règle ajoutée :

```bash
./scan.sh code
```

🎯 **Objectif : 4 findings** (`Ran 4 rules on 1 file: 4 findings.`).

> **Bloqué ?** Comparez avec `solution/security.yaml`. Mais essayez d'abord —
> écrire la règle soi-même est tout l'intérêt du lab.

---

## Étape 4 — Scanner les dépendances

Votre code peut être parfait et le projet quand même vulnérable… à cause d'une
**librairie tierce**. Lancez :

```bash
./scan.sh deps
```

Décodage de la sortie de `composer audit` :

```
Found 3 security vulnerability advisories affecting 1 package:   ← 3 failles, 1 paquet touché
+-------------------+-------------------------------------------------+
| Package           | phpmailer/phpmailer                             |  ← le paquet fautif
| Severity          | high                                           |  ← criticité
| CVE               | CVE-2021-34551                                 |  ← identifiant public de la faille
| Title             | RCE affecting Windows hosts via UNC paths...   |  ← résumé
| Affected versions | <6.5.0                                          |  ← vous êtes en 6.1.0 → touché
| URL               | https://github.com/PHPMailer/...               |  ← détails + correctif
+-------------------+-------------------------------------------------+
```

**Comment corriger ?** Monter la dépendance au-dessus de la version corrigée :

```bash
# Mettez "phpmailer/phpmailer": "^6.5" dans composer.json, puis :
./scan.sh deps     # doit maintenant ne plus rien remonter
```

> **Pourquoi `composer.lock` est committé ?** Pour que `composer audit` analyse
> *exactement* les versions que tourne la prod — pas « la dernière en date ».
> C'est aussi ce qui garantit la reproductibilité entre vos machines.

---

## Étape 5 — Brancher la CI (la pipeline est fournie)

`.github/workflows/security.yml` contient **deux jobs**, un par front :

- `semgrep` → relance vos règles avec `--error` (échec si un `ERROR` matche)
- `composer-audit` → `composer install` puis `composer audit`

Poussez et observez l'onglet **Actions** :

```bash
git add .
git commit -m "ci: Policy as Code PHP (Semgrep + composer audit)"
git push
```

➡️ **La pipeline doit échouer** (rouge) : le code contient 4 violations et la
dépendance est vulnérable. C'est le comportement attendu — la CI fait son
travail de garde-fou.

**Pour la faire passer au vert** (exercice bonus) : corrigez `src/Api.php` en
vous inspirant de `solution/Api.fixed.php`, montez `phpmailer` en `^6.5`,
re-poussez. Les deux jobs doivent passer au vert.

---

## Livrables attendus

1. Sortie de `./scan.sh code` montrant **4 findings**.
2. Sortie de `./scan.sh deps` montrant les CVE de PHPMailer.
3. Les **3 règles Semgrep** que vous avez écrites (`policies/security.yaml`).
4. Capture de la pipeline GitHub Actions **en échec**.
5. *(Bonus)* La même pipeline **au vert** après correction.

---

## Aller plus loin

- **Règles communautaires** : `semgrep --config p/php src/` applique des
  centaines de règles prêtes à l'emploi (nécessite un accès réseau).
- **Intégration éditeur** : extension Semgrep pour VS Code → détection en direct.
- **Faux positifs** : commentez `// nosemgrep: <id>` au-dessus d'une ligne
  pour l'exclure sciemment.

---

## Alternative sans Docker

Versions **non garanties** (c'est tout l'intérêt d'épingler via Docker), mais possible :

```bash
# Semgrep
pip install semgrep==1.97.0
semgrep --config policies/security.yaml src/

# Composer (https://getcomposer.org/download/)
composer install
composer audit
```

---

## Mémo des commandes

```bash
bash install.sh        # préparer les images épinglées
./scan.sh code         # scanner le code (Semgrep)
./scan.sh deps         # scanner les dépendances (composer audit)
./scan.sh              # les deux
```
