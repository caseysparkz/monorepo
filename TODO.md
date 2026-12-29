# To Do

1. Build [policy][pol] checks into [CI/CD][ci].
1. Upgrade Ansible dependency `community.general` from `13.a.b' => '14.x.y'.
   References:
   1. [ansible/requirements.yml][ans-all-req]
   1. [ansible/collections/caseysparkz/environment/galaxy.yml][ans-env-req]
   1. [ansible/collections/caseysparkz/security/galaxy.yml][ans-sec-req]

<!-- Links -->
[ans-all-req]: ./ansible/requirements.yml
[ans-env-req]: ./ansible/collections/caseysparkz/environment/galaxy.yml
[ans-sec-req]: ./ansible/collections/caseysparkz/security/galaxy.yml
[ci]: ./dagger/README.md
[pol]: ./policy/README.md
