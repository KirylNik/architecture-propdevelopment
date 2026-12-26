# Роли в Kubernetes

У каждого домена свой namespace: `sales`, `housing`, `finance`, `data`. Привилегированные контейнеры в них запрещены (Pod Security, уровень baseline).

| Роль | Права роли | Группы пользователей |
| --- | --- | --- |
| cluster-viewer (ClusterRole) | Просмотр подов, логов, сервисов, деплойментов, конфигов и нод во всём кластере: get, list, watch. Секреты не видит | `viewers`: владельцы продуктов, бизнес-аналитики, менеджеры; `operators` |
| cluster-operator (ClusterRole) | Настройка кластера: создание namespace, изменение нод, классы хранилищ | `operators`: DevOps-инженеры, инженеры по эксплуатации |
| workload-operator (ClusterRole, привязана в namespace доменов) | Деплойменты, поды, сервисы, конфиги, задачи, сетевые политики. В системных namespace и с секретами работать не может | `operators` |
| security-admin (ClusterRole) | Просмотр секретов, ролей и привязок во всём кластере. Приложения не меняет | `security`: специалист по ИБ |
| developer (Role в каждом namespace) | Работа с приложениями своего домена: деплойменты, поды, сервисы, конфиги, логи. Секреты и чужие namespace не видит | `sales-developers`, `housing-developers`, `finance-developers`, `data-developers`: разработчики доменов |

## Запуск

```shell
minikube start
./1-create-users.sh
./2-create-roles.sh
./3-bind-roles.sh
```

Проверка:

```shell
kubectl auth can-i get secrets -A --as=irina --as-group=security
kubectl auth can-i get secrets -A --as=olga --as-group=viewers
```

Первая команда ответит `yes`, вторая `no`.
