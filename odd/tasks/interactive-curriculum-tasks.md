# Interactive curriculum tasks

Turn the curricular task cards into container-executable guided labs.

## Specs

S1. “debe permitir de forma interactiva poder realizar lo que se necesita, no solo mostrar las instrucciones, corrige esto de forma didactica y como un experto en devops”

S2. “Laboratorio ejecutable”: “Cada tarea se convierte en ejercicios realizables y verificables dentro del contenedor; la instalación de VM se sustituye por una simulación equivalente.”

S3. “📘 Unidad 2: Instalación y Configuración de Ubuntu Server” with “Instalar Ubuntu Server LTS en máquina virtual, configurar el sistema y aplicar hardening básico de seguridad.”

S4. “📘 Unidad 4: Docker y Containerización” with “Dominar Docker para crear, ejecutar y orquestar contenedores en entornos de desarrollo y producción.”

S5. “📘 Unidad 9: Apache HTTP Server” with “Instalar, configurar y asegurar Apache HTTP Server para entornos de producción con VirtualHosts y hardening.”

S6. “📘 Unidad 10: Nginx y SSL” with “Configurar Nginx como servidor web y reverse proxy con SSL/TLS para producción segura.”

## Tasks

- T1 · S1-S2 · Map existing interactive validators and define the task-lab model · inline · 461b13c
- T2 · S1-S3 · Implement guided, verifiable Ubuntu simulation · inline · c74bd2e
- T3 · S1-S4 · Implement guided, verifiable Docker practice · inline · 011c35e
- T4 · S1-S5 · Implement guided, verifiable Apache practice · inline · 64b1370
- T5 · S1-S6 · Implement guided, verifiable Nginx/TLS practice · inline · c6490a6
- T6 · S1-S6 · Verify menu integration, docs and automated checks · inline · 8f2b639, 8f65859

## Log

L1. “muy bien excepto que debe permitir de forma interactiva poder realizar lo que se necesita, no solo mostrar las instrucciones, corrige esto de forma didactica y como un experto en devops”

L2. User selected: “Laboratorio ejecutable”.

L3. Architecture map: use a separate curriculum-lab registry and generic engine; persist task-local learner artifacts under `$HOME/laboratorio/curriculum/<id>`, and keep simulation/validation isolated from host resources.

L4. T2 implemented: `ubuntu-server` uses a five-step simulated VM workflow with persisted per-lab state, hints, validation, and task-menu launch integration.

L5. Implemented T3-T5: Docker validates real, labelled daemon resources bound to localhost; Apache and Nginx/TLS validate isolated local configurations and safe syntax checks. All task-menu entries now launch their respective labs.

L6. Runtime verification found that the socket group GID differs from the image's `docker` group. The direct and Compose instructions now require the host socket GID (`DOCKER_GID` / `--group-add`) so the non-root student account can use Docker.

L7. Follow-up verification hardens Nginx against forged syntax evidence by rerunning `nginx -t` without starting a service, and validates live Compose container labels, project ownership and localhost binding. Focused stub tests cover rejected unsafe runtime states; CI runs the full curriculum test set while retaining metrics checks.

L8. Native high-risk review required a bounded correction: preserve and restore the legacy `pista` alias on return to normal labs, capture Apache config-test stderr as evidence, and use BSD `stat -f` in the macOS Compose instructions. The corrected candidate was approved.
