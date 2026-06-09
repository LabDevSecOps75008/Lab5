# Lab 5 — Policy as Code avec OPA / Conftest

**Durée estimée : 1h** &nbsp;|&nbsp; **Stack : Kubernetes YAML** &nbsp;|&nbsp; **Outil : Conftest / OPA**

---

## Contexte

Un manifeste Kubernetes pour l'API `freemobile-netops-api` vient d'arriver pour review.
Votre mission : écrire des règles Rego qui détectent automatiquement les mauvaises configurations de sécurité, puis intégrer ces vérifications dans une pipeline CI.

Le **Policy as Code** permet d'encoder les standards de sécurité sous forme de règles vérifiables automatiquement — comme des tests unitaires pour vos configurations.

---

## Prérequis

| Outil | Vérification |
|-------|-------------|
| curl | `curl --version` |
| Compte GitHub | accès à l'onglet Actions |

---

## Structure du projet

```
Lab5/
├── configs/
│   └── pod.yaml              ← Manifeste Kubernetes (intentionnellement non-conforme)
├── policy/
│   └── policy.rego           ← Règles Rego (1 exemple + 3 à compléter)
├── install.sh                ← Installation de Conftest
└── .github/
    └── workflows/
        └── security.yml      ← Pipeline CI à compléter
```

---

## Étape 0 — Installer Conftest

[Conftest](https://www.conftest.dev/) est un outil open source qui exécute des règles Rego sur des fichiers de configuration (YAML, JSON, Terraform, Dockerfile…).

```bash
bash install.sh
conftest --version
```

---

## Étape 1 — Premier scan

```bash
conftest test configs/ -p policy/
```

Vous devez voir **1 violation**. Lisez le message — il correspond à la règle d'exemple dans `policy/policy.rego`.

---

## Étape 2 — Analyser le manifeste

Ouvrez `configs/pod.yaml` et identifiez les **3 autres problèmes de sécurité** (indices dans les commentaires TODO de `policy/policy.rego`).

---

## Étape 3 — Écrire les règles Rego manquantes

Complétez les 3 règles TODO dans `policy/policy.rego`.
Relancez le scan après chaque règle ajoutée :

```bash
conftest test configs/ -p policy/
```

Objectif : **4 violations**.

---

## Étape 4 — Construire la pipeline CI

Complétez `.github/workflows/security.yml` pour que la pipeline :
1. Installe Conftest
2. Lance `conftest test` sur les configs
3. Échoue si des violations sont détectées

```bash
git add .
git commit -m "ci: pipeline Conftest OPA"
git push
```

Observez le résultat sur l'onglet **Actions**. La pipeline doit échouer — le manifeste contient des violations.

---

## Livrables attendus

- La sortie de `conftest test configs/ -p policy/` avec 4 violations.
- La pipeline CI en échec (screenshot GitHub Actions).
- Les 3 règles Rego que vous avez écrites.
