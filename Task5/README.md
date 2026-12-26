# Сетевые политики

Minikube нужен с Calico, стандартная сеть может не применять политики:

```shell
minikube start --cni=calico
```

Сервисы:

```shell
kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80
kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port 80
```

Политики:

```shell
kubectl apply -f non-admin-api-allow.yaml
```

Проверка, первый запрос проходит, второй нет:

```shell
kubectl exec front-end-app -- curl -s --max-time 2 http://back-end-api-app
kubectl exec front-end-app -- curl -s --max-time 2 http://admin-back-end-api-app
```

Под без метки не достучится ни до одного сервиса:

```shell
kubectl run test-$RANDOM --rm -i -t --image=alpine -- sh
wget -qO- --timeout=2 http://back-end-api-app
```
