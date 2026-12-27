# Дипломный практикум в Yandex.Cloud. Потапчук Сергей.
  * [Цели:](#цели)
  * [Этапы выполнения:](#этапы-выполнения)
     * [Создание облачной инфраструктуры](#создание-облачной-инфраструктуры)
     * [Создание Kubernetes кластера](#создание-kubernetes-кластера)
     * [Создание тестового приложения](#создание-тестового-приложения)
     * [Подготовка cистемы мониторинга и деплой приложения](#подготовка-cистемы-мониторинга-и-деплой-приложения)
     * [Установка и настройка CI/CD](#установка-и-настройка-cicd)
  * [Что необходимо для сдачи задания?](#что-необходимо-для-сдачи-задания)
  * [Как правильно задавать вопросы дипломному руководителю?](#как-правильно-задавать-вопросы-дипломному-руководителю)

**Перед началом работы над дипломным заданием изучите [Инструкция по экономии облачных ресурсов](https://github.com/netology-code/devops-materials/blob/master/cloudwork.MD).**

---
## Цели:

1. Подготовить облачную инфраструктуру на базе облачного провайдера Яндекс.Облако.
2. Запустить и сконфигурировать Kubernetes кластер.
3. Установить и настроить систему мониторинга.
4. Настроить и автоматизировать сборку тестового приложения с использованием Docker-контейнеров.
5. Настроить CI для автоматической сборки и тестирования.
6. Настроить CD для автоматического развёртывания приложения.

---
## Этапы выполнения:


### Создание облачной инфраструктуры

Для начала необходимо подготовить облачную инфраструктуру в ЯО при помощи [Terraform](https://www.terraform.io/).

Особенности выполнения:

- Бюджет купона ограничен, что следует иметь в виду при проектировании инфраструктуры и использовании ресурсов;
Для облачного k8s используйте региональный мастер(неотказоустойчивый). Для self-hosted k8s минимизируйте ресурсы ВМ и долю ЦПУ. В обоих вариантах используйте прерываемые ВМ для worker nodes.

Предварительная подготовка к установке и запуску Kubernetes кластера.

1. Создайте сервисный аккаунт, который будет в дальнейшем использоваться Terraform для работы с инфраструктурой с необходимыми и достаточными правами. Не стоит использовать права суперпользователя
2. Подготовьте [backend](https://developer.hashicorp.com/terraform/language/backend) для Terraform:  
   а. Рекомендуемый вариант: S3 bucket в созданном ЯО аккаунте(создание бакета через TF)
   б. Альтернативный вариант:  [Terraform Cloud](https://app.terraform.io/)
3. Создайте конфигурацию Terrafrom, используя созданный бакет ранее как бекенд для хранения стейт файла. Конфигурации Terraform для создания сервисного аккаунта и бакета и основной инфраструктуры следует сохранить в разных папках.
4. Создайте VPC с подсетями в разных зонах доступности.
5. Убедитесь, что теперь вы можете выполнить команды `terraform destroy` и `terraform apply` без дополнительных ручных действий.
6. В случае использования [Terraform Cloud](https://app.terraform.io/) в качестве [backend](https://developer.hashicorp.com/terraform/language/backend) убедитесь, что применение изменений успешно проходит, используя web-интерфейс Terraform cloud.

Ожидаемые результаты:

1. Terraform сконфигурирован и создание инфраструктуры посредством Terraform возможно без дополнительных ручных действий, стейт основной конфигурации сохраняется в бакете или Terraform Cloud
2. Полученная конфигурация инфраструктуры является предварительной, поэтому в ходе дальнейшего выполнения задания возможны изменения.

### Решение

Сервисный аккаунт, бакет и сеть создал Terraform. Конфигурация лежит в двух каталогах: `terraform/bootstrap` и `terraform/infrastructure`.

В `bootstrap` создаётся аккаунт `diplom-terraform`. На каталог ему выданы роли `storage.admin`, `vpc.admin`, `compute.admin` и `container-registry.admin`. Там же создаются авторизованный ключ, статический ключ и бакет `potapchuksa-diplom-tfstate`. Стейт этой части локальный. После `apply` Terraform записывает ключ и `backend.hcl` в `~/.config/diplom/`. `cloud_id` и `folder_id` берутся из `personal.auto.tfvars`.

```bash
cd ~/devops-final/01-diploma/terraform/bootstrap
terraform init
terraform apply
```

![](img/img-01-01.png)

`bootstrap` применился, создано 9 ресурсов.

![](img/img-01-02.png)

Сервисный аккаунт `diplom-terraform` и роли на каталог.

![](img/img-01-03.png)

Бакет `potapchuksa-diplom-tfstate`, в нём каталог `infrastructure`.

Сеть создаётся из `infrastructure`. Стейт пишется в бакет. В сети `diplom` три подсети: `10.10.1.0/24` в `ru-central1-a`, `10.10.2.0/24` в `ru-central1-b`, `10.10.3.0/24` в `ru-central1-d`.

```bash
cd ~/devops-final/01-diploma/terraform/infrastructure
terraform init -backend-config=$HOME/.config/diplom/backend.hcl
terraform apply -var-file=../bootstrap/personal.auto.tfvars
```

![](img/img-01-04.png)

`infrastructure` применился, создано 4 ресурса.

![](img/img-01-05.png)

Сеть `diplom` и подсети `diplom-a`, `diplom-b`, `diplom-d`.

Проверил `terraform destroy` и `terraform apply` без ручных действий в консоли. В каталоге `infrastructure` лежит `personal.auto.tfvars`, ключ и `backend.hcl` — в `~/.config/diplom/`.

```bash
cd ~/devops-final/01-diploma/terraform/infrastructure
terraform destroy
terraform apply
```

![](img/img-01-06.png)

Сеть и подсети удалены, уничтожено 4 ресурса.

![](img/img-01-07.png)

Сеть создана снова, добавлено 4 ресурса.

![](img/img-01-08.png)

Сеть `diplom` и подсети `diplom-a`, `diplom-b`, `diplom-d` после повторного создания.

В бакете включено версионирование. Стейт основной конфигурации хранится в `infrastructure/terraform.tfstate`.

![](img/img-01-09.png)

В бакете три версии стейта: первый `apply`, `destroy` и повторный `apply`.

---
### Создание Kubernetes кластера

На этом этапе необходимо создать [Kubernetes](https://kubernetes.io/ru/docs/concepts/overview/what-is-kubernetes/) кластер на базе предварительно созданной инфраструктуры.   Требуется обеспечить доступ к ресурсам из Интернета.

Это можно сделать двумя способами:

1. Рекомендуемый вариант: самостоятельная установка Kubernetes кластера.  
   а. При помощи Terraform подготовить как минимум 3 виртуальных машины Compute Cloud для создания Kubernetes-кластера. Тип виртуальной машины следует выбрать самостоятельно с учётом требовании к производительности и стоимости. Если в дальнейшем поймете, что необходимо сменить тип инстанса, используйте Terraform для внесения изменений.  
   б. Подготовить [ansible](https://www.ansible.com/) конфигурации, можно воспользоваться, например [Kubespray](https://kubernetes.io/docs/setup/production-environment/tools/kubespray/)  
   в. Задеплоить Kubernetes на подготовленные ранее инстансы, в случае нехватки каких-либо ресурсов вы всегда можете создать их при помощи Terraform.
2. Альтернативный вариант: воспользуйтесь сервисом [Yandex Managed Service for Kubernetes](https://cloud.yandex.ru/services/managed-kubernetes)  
  а. С помощью terraform resource для [kubernetes](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/kubernetes_cluster) создать **региональный** мастер kubernetes с размещением нод в разных 3 подсетях      
  б. С помощью terraform resource для [kubernetes node group](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/kubernetes_node_group)
  
Ожидаемый результат:

1. Работоспособный Kubernetes кластер.
2. В файле `~/.kube/config` находятся данные для доступа к кластеру.
3. Команда `kubectl get pods --all-namespaces` отрабатывает без ошибок.

### Решение

Кластер ставлю сам на своих виртуальных машинах. Terraform создаёт машины, сеть и инвентарь Ansible.

Для входа из интернета есть бастион с публичным адресом. Узлы кластера без публичного адреса, в интернет выходят через NAT-шлюз `diplom-nat` и таблицу маршрутизации `diplom-rt`.

Четыре прерываемые машины Debian 12, платформа `standard-v3`: 2 vCPU с долей 20%, 2 ГБ RAM, диск 10 ГБ HDD. `bastion` и `k8s-master` стоят в `ru-central1-a`, `k8s-worker-1` в `ru-central1-e`, `k8s-worker-2` в `ru-central1-d`. Пользователь на машинах `debian`.

Подсеть `10.10.2.0/24` сначала планировалась в `ru-central1-b`, как на скринах первого этапа. При создании `k8s-worker-1` зона `ru-central1-b` оказалась недоступна, поэтому подсеть и воркер перенесены в `ru-central1-e`.

Группа `diplom-bastion` принимает SSH снаружи. Группа `diplom-k8s` принимает SSH и порт 6443 с бастиона, между узлами кластера разрешён любой трафик.

После `apply` Terraform записывает `ansible/inventory.ini`. Узлы кластера в инвентаре ходят через бастион.

```bash
cd ~/devops-final/01-diploma/terraform/infrastructure
terraform init
terraform apply
```

![](img/img-02-01.png)

После переноса подсети в `ru-central1-e` созданы оставшиеся 3 ресурса.

![](img/img-02-02.png)

Четыре виртуальные машины запущены: `bastion`, `k8s-master`, `k8s-worker-1` и `k8s-worker-2`.

![](img/img-02-03.png)

Сеть `diplom` и подсети `diplom-a`, `diplom-e`, `diplom-d`. У каждой таблица маршрутизации `diplom-rt`.

![](img/img-02-04.png)

NAT-шлюз `diplom-nat`.

![](img/img-02-05.png)

Таблица `diplom-rt`: маршрут `0.0.0.0/0` через шлюз `diplom-nat`.

![](img/img-02-06.png)

Группа безопасности `diplom-bastion`: SSH на порт 22.

![](img/img-02-07.png)

Группа безопасности `diplom-k8s`: SSH и API Kubernetes с бастиона, трафик между узлами кластера.

Проверил доступ Ansible ко всем машинам.

```bash
cd ~/devops-final/01-diploma/ansible
ansible all -m ping
```

![](img/img-02-08.png)

Все четыре узла отвечают `pong`. Мастер и воркеры доступны через бастион.

Кластер ставлю Ansible: `containerd`, Kubernetes 1.38, `kubeadm` и Flannel. Сеть подов `10.244.0.0/16`.

```bash
cd ~/devops-final/01-diploma/ansible
ansible-playbook site.yml
```

![](img/img-02-09.png)

Playbook завершился без ошибок на мастере, воркерах и `localhost`.

После playbook kubeconfig лежит в `~/.kube/config`, `kubectl` — в `~/.local/bin`. API мастера доступен с бастиона, поэтому с `debian-lab` открываю SOCKS-туннель.

```bash
export PATH="$HOME/.local/bin:$PATH"
BASTION=$(awk '$1=="bastion" {split($2,a,"="); print a[2]}' inventory.ini)
ssh -f -N -D 127.0.0.1:1080 debian@"$BASTION"
```

![](img/img-02-10.png)

Открыт SOCKS-туннель до бастиона на локальный порт 1080.

```bash
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl get nodes
```

![](img/img-02-11.png)

Узлы `k8s-master`, `k8s-worker-1` и `k8s-worker-2` в статусе Ready.

```bash
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl get pods --all-namespaces
```

![](img/img-02-12.png)

Системные поды и Flannel в статусе Running.

---
### Создание тестового приложения

Для перехода к следующему этапу необходимо подготовить тестовое приложение, эмулирующее основное приложение разрабатываемое вашей компанией.

Способ подготовки:

1. Рекомендуемый вариант:  
   а. Создайте отдельный git репозиторий с простым nginx конфигом, который будет отдавать статические данные.  
   б. Подготовьте Dockerfile для создания образа приложения.  
2. Альтернативный вариант:  
   а. Используйте любой другой код, главное, чтобы был самостоятельно создан Dockerfile.

Ожидаемый результат:

1. Git репозиторий с тестовым приложением и Dockerfile.
2. Регистри с собранным docker image. В качестве регистри может быть DockerHub или [Yandex Container Registry](https://cloud.yandex.ru/services/container-registry), созданный также с помощью terraform.

### Решение

Тестовое приложение лежит в отдельном репозитории [netology-homework-26-devops-final-app](https://github.com/potapchuksa/netology-homework-26-devops-final-app). Nginx отдаёт статическую страницу `index.html`. Образ собирается своим Dockerfile на базе `nginx:alpine`.

```bash
cd ~/devops-final-app
docker build -t vezhlivec/diplom-nginx:latest .
docker run --rm -p 8080:80 vezhlivec/diplom-nginx:latest
```

![](img/img-03-01.png)

Страница открывается по адресу http://192.168.100.150:8080.

Образ отправил в Docker Hub: [vezhlivec/diplom-nginx](https://hub.docker.com/r/vezhlivec/diplom-nginx).

```bash
docker login -u vezhlivec
docker push vezhlivec/diplom-nginx:latest
```

![](img/img-03-02.png)

Образ `vezhlivec/diplom-nginx:latest` отправлен в Docker Hub.

![](img/img-03-03.png)

В Docker Hub репозиторий `vezhlivec/diplom-nginx`, тег `latest`.

Репозиторий приложения запушил на GitHub.

```bash
cd ~/devops-final-app
git add Dockerfile nginx.conf index.html README.md .gitignore
git commit -m "Add test nginx application and Dockerfile"
git push -u origin main
```

![](img/img-03-04.png)

На GitHub репозиторий с Dockerfile, конфигом nginx и статикой.

---
### Подготовка cистемы мониторинга и деплой приложения

Уже должны быть готовы конфигурации для автоматического создания облачной инфраструктуры и поднятия Kubernetes кластера.  
Теперь необходимо подготовить конфигурационные файлы для настройки нашего Kubernetes кластера.

Цель:
1. Задеплоить в кластер [prometheus](https://prometheus.io/), [grafana](https://grafana.com/), [alertmanager](https://github.com/prometheus/alertmanager), [экспортер](https://github.com/prometheus/node_exporter) основных метрик Kubernetes.
2. Задеплоить тестовое приложение, например, [nginx](https://www.nginx.com/) сервер отдающий статическую страницу.

Способ выполнения:
1. Воспользоваться пакетом [kube-prometheus](https://github.com/prometheus-operator/kube-prometheus), который уже включает в себя [Kubernetes оператор](https://operatorhub.io/) для [grafana](https://grafana.com/), [prometheus](https://prometheus.io/), [alertmanager](https://github.com/prometheus/alertmanager) и [node_exporter](https://github.com/prometheus/node_exporter). Альтернативный вариант - использовать набор helm чартов от [bitnami](https://github.com/bitnami/charts/tree/main/bitnami).

### Решение

Мониторинг ставлю пакетом `kube-prometheus` ветки `release-0.19`. Манифесты лежат в `kubernetes/kube-prometheus`: в `setup` namespace `monitoring` и CRD, рядом сам стек. Сначала ставлю CRD, затем остальные объекты.

```bash
cd ~/devops-final/01-diploma/kubernetes/kube-prometheus
export PATH="$HOME/.local/bin:$PATH"
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply --server-side -f setup
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl wait --for=condition=Established --all CustomResourceDefinition --namespace=monitoring
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f .
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl get pods -n monitoring
```

![](img/img-04-01.png)

Поды Prometheus, Grafana, Alertmanager и node-exporter в статусе Running.

Тестовое приложение ставлю из `kubernetes/app`. Deployment `diplom-nginx` поднимает две реплики образа `vezhlivec/diplom-nginx:latest`. Service сначала был `ClusterIP`.

```bash
cd ~/devops-final/01-diploma/kubernetes/app
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f .
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl get pods,svc -l app=diplom-nginx
```

![](img/img-04-02.png)

Два пода `diplom-nginx` в статусе Running, Service `diplom-nginx` создан.

Дальше Service приложения перевожу в `NodePort` `30080`, Service Grafana — в `NodePort` `30300`. В Prometheus добавляю метку `cluster=diplom`: её ждут дашборды kube-prometheus. В `grafana.ini` задаю адрес `grafana.vezhlivec.top` и оставляю автообновление встроенных плагинов выключенным: Grafana 13.2.2 в этом пакете работает с файловой системой только для чтения, обновление плагина Prometheus срывалось, источник данных пропадал. Лимит памяти Grafana поднимаю до `768Mi`.

Снаружи приложение и Grafana открываются по HTTP на порту 80. Группа `diplom-bastion` принимает HTTP. Группа `diplom-k8s` принимает NodePort `30080` и `30300` с бастиона. A-записи `app.vezhlivec.top` и `grafana.vezhlivec.top` указывают на бастион.

В Ansible для этого этапа три изменения. В `site.yml` первым play идёт бастион с ролью `proxy`. В `group_vars/all.yml` заданы имена `app.vezhlivec.top` и `grafana.vezhlivec.top` и порты `30080` и `30300`. Роль `proxy` ставит nginx на бастион и проксирует эти имена на NodePort воркеров.

Воркерам мониторинга не хватило 2 ГБ RAM: Grafana упиралась в лимит памяти, узлы были заняты. Память `k8s-worker-1` и `k8s-worker-2` поднимаю до 4 ГБ, процессор оставляю прежним. Для смены памяти Terraform останавливает машину, поэтому в `compute.tf` стоит `allow_stopping_for_update = true`.

```bash
unset HTTPS_PROXY
cd ~/devops-final/01-diploma/terraform/infrastructure
terraform apply
```

```bash
cd ~/devops-final/01-diploma/ansible
ansible-playbook site.yml --limit bastion
```

```bash
cd ~/devops-final/01-diploma
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f kubernetes/app/service.yaml
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f kubernetes/kube-prometheus/grafana-service.yaml
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f kubernetes/kube-prometheus/grafana-config.yaml
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f kubernetes/kube-prometheus/grafana-deployment.yaml
HTTPS_PROXY=socks5://127.0.0.1:1080 kubectl apply -f kubernetes/kube-prometheus/prometheus-prometheus.yaml
```

Grafana открывается по адресу http://grafana.vezhlivec.top, логин `admin`. Дашборд Kubernetes / Compute Resources / Cluster показывает состояние кластера.

![](img/img-04-03.png)

Дашборд кластера `diplom`: CPU, память и нагрузка по namespace.

Приложение открывается по адресу http://app.vezhlivec.top.

![](img/img-04-04.png)

На странице имя и текст тестового приложения итоговой работы.

### Деплой инфраструктуры в terraform pipeline

1. Если на первом этапе вы не воспользовались [Terraform Cloud](https://app.terraform.io/), то задеплойте и настройте в кластере [atlantis](https://www.runatlantis.io/) для отслеживания изменений инфраструктуры. Альтернативный вариант 3 задания: вместо Terraform Cloud или atlantis настройте на автоматический запуск и применение конфигурации terraform из вашего git-репозитория в выбранной вами CI-CD системе при любом комите в main ветку. Предоставьте скриншоты работы пайплайна из CI/CD системы.

### Решение

Пайплайн ставлю в GitHub Actions: репозиторий диплома уже на GitHub. Workflow лежит в `.github/workflows/terraform.yml`. Он запускается при коммите в `main`, если менялись файлы `01-diploma/terraform/infrastructure/` или сам workflow.

Runner ставит Terraform 1.14.8, собирает ключ сервисного аккаунта, `personal.auto.tfvars` и `backend.hcl` из секретов репозитория и выполняет `terraform init`, `plan` и `apply` в каталоге `infrastructure`. Каталог `bootstrap` остаётся локальным. Секреты кладу в настройках репозитория GitHub: Settings → Secrets and variables → Actions.

![](img/img-04-05.png)

В репозитории заведены секреты пайплайна.

Первый запуск прошёл после коммита workflow в `main`.

![](img/img-04-06.png)

Run **Terraform infrastructure** завершился успешно, job `apply` зелёный.

![](img/img-04-07.png)

`terraform plan`: облачные ресурсы без изменений. Создаётся только `inventory.ini` на runner, этого файла нет в git.

![](img/img-04-08.png)

`terraform apply` завершился: `Apply complete`, добавлен inventory на runner.

Ожидаемый результат:
1. Git репозиторий с конфигурационными файлами для настройки Kubernetes.
2. Http доступ на 80 порту к web интерфейсу grafana.
3. Дашборды в grafana отображающие состояние Kubernetes кластера.
4. Http доступ на 80 порту к тестовому приложению.
5. Atlantis или terraform cloud или ci/cd-terraform
---
### Установка и настройка CI/CD

Осталось настроить ci/cd систему для автоматической сборки docker image и деплоя приложения при изменении кода.

Цель:

1. Автоматическая сборка docker образа при коммите в репозиторий с тестовым приложением.
2. Автоматический деплой нового docker образа.

Можно использовать [teamcity](https://www.jetbrains.com/ru-ru/teamcity/), [jenkins](https://www.jenkins.io/), [GitLab CI](https://about.gitlab.com/stages-devops-lifecycle/continuous-integration/) или GitHub Actions.

Ожидаемый результат:

1. Интерфейс ci/cd сервиса доступен по http.
2. При любом коммите в репозиторие с тестовым приложением происходит сборка и отправка в регистр Docker образа.
3. При создании тега (например, v1.0.0) происходит сборка и отправка с соответствующим label в регистри, а также деплой соответствующего Docker образа в кластер Kubernetes.

### Решение

CI/CD ставлю в GitHub Actions в репозитории приложения [netology-homework-26-devops-final-app](https://github.com/potapchuksa/netology-homework-26-devops-final-app). Интерфейс: [Actions](https://github.com/potapchuksa/netology-homework-26-devops-final-app/actions). Workflow лежит в `.github/workflows/docker.yml`.

Коммит в `main` собирает образ и отправляет `vezhlivec/diplom-nginx:latest`. Тег `v*` дополнительно отправляет образ с этим label и запускает job `deploy`. API Kubernetes доступен с бастиона, поэтому runner заходит по SSH на бастион и оттуда на мастер. Для пайплайна сделал отдельный ключ `diplom-deploy`. Секреты кладу в настройках репозитория приложения: Settings → Secrets and variables → Actions.

![](img/img-05-01.png)

В репозитории приложения заведены секреты `BASTION_HOST`, `DOCKERHUB_TOKEN`, `DOCKERHUB_USERNAME`, `MASTER_HOST` и `SSH_PRIVATE_KEY`.

Первый запуск прошёл после коммита workflow в `main`.

```bash
cd ~/devops-final-app
git add .github/workflows/docker.yml
git commit -m "Add GitHub Actions build and deploy workflow"
git push origin main
```

![](img/img-05-02.png)

Run **Build and deploy** завершился успешно, job `build` зелёный.

Чтобы на странице было видно новую версию, добавил строку `Версия v1.0.0` и запушил изменение в `main`. До выкладки в кластер страница выглядела так:

![](img/img-05-03.png)

На странице имя и текст тестового приложения.

Первый пуш тега `v1.0.0` собрал образ, job `deploy` завершился с ошибкой.

![](img/img-05-04.png)

В списке run красный первый запуск тега `v1.0.0`. Коммиты в `main` зелёные.

![](img/img-05-05.png)

В логе job `deploy`: `unknown option -- o`. В workflow ключ мастера снимался командой `ssh-keyscan -o ProxyCommand=...`. У `ssh-keyscan` этой опции нет, шаг остановился до SSH на мастер.

Исправил workflow: ключ бастиона по-прежнему снимает `ssh-keyscan`, ключ мастера runner получает через SSH на бастион. После коммита переставил тег `v1.0.0` на новый коммит.

```bash
cd ~/devops-final-app
git add .github/workflows/docker.yml
git commit -m "Fix SSH host key scan for Kubernetes deploy"
git push origin main
git tag -d v1.0.0
git push origin :refs/tags/v1.0.0
git tag v1.0.0
git push origin v1.0.0
```

![](img/img-05-06.png)

Run тега `v1.0.0` завершился успешно: зелёные job `build` и `deploy`.

![](img/img-05-07.png)

На странице http://app.vezhlivec.top появилась строка `Версия v1.0.0`. Образ в Docker Hub: [vezhlivec/diplom-nginx](https://hub.docker.com/r/vezhlivec/diplom-nginx), теги `latest` и `v1.0.0`.

---
## Что необходимо для сдачи задания?

1. Репозиторий с конфигурационными файлами Terraform и готовность продемонстрировать создание всех ресурсов с нуля.
2. Пример pull request с комментариями созданными atlantis'ом или снимки экрана из Terraform Cloud или вашего CI-CD-terraform pipeline.
3. Репозиторий с конфигурацией ansible, если был выбран способ создания Kubernetes кластера при помощи ansible.
4. Репозиторий с Dockerfile тестового приложения и ссылка на собранный docker image.
5. Репозиторий с конфигурацией Kubernetes кластера.
6. Ссылка на тестовое приложение и веб интерфейс Grafana с данными доступа.
7. Все репозитории рекомендуется хранить на одном ресурсе (github, gitlab)

