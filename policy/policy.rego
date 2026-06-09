package main

import rego.v1

# Exemple : refuser les images avec le tag :latest
deny contains msg if {
    some container in input.spec.containers
    endswith(container.image, ":latest")
    msg := sprintf("Container '%s' utilise ':latest' — précisez une version exacte", [container.name])
}

# TODO : refuser les conteneurs pouvant s'exécuter en root (runAsNonRoot absent ou false)

# TODO : refuser les conteneurs en mode privilégié

# TODO : refuser les conteneurs sans resources.limits
