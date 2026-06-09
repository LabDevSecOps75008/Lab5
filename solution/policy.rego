package main

import rego.v1

deny contains msg if {
    some container in input.spec.containers
    endswith(container.image, ":latest")
    msg := sprintf("Container '%s' utilise ':latest' — précisez une version exacte", [container.name])
}

deny contains msg if {
    some container in input.spec.containers
    not container.securityContext.runAsNonRoot == true
    msg := sprintf("Container '%s' peut s'exécuter en root — définissez runAsNonRoot: true", [container.name])
}

deny contains msg if {
    some container in input.spec.containers
    container.securityContext.privileged == true
    msg := sprintf("Container '%s' est en mode privilégié — définissez privileged: false", [container.name])
}

deny contains msg if {
    some container in input.spec.containers
    not container.resources.limits
    msg := sprintf("Container '%s' n'a pas de resources.limits — définissez les limites CPU et mémoire", [container.name])
}
