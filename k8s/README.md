# Atelier 7–8 : Minikube (option Kubernetes)

Les manifestes sont préparés pour une deuxième instance de démonstration, distincte de Docker Compose.

1. Installer Minikube et kubectl depuis les sources officielles; démarrer Docker Desktop.
2. Démarrer le cluster : `minikube start --driver=docker --cpus=2 --memory=3072 --disk-size=20g`.
3. Charger les images locales après le build : 
   ```
   minikube image load maghrebiyassine-4ssa7-gestionprojets-backend:1.0
   minikube image load maghrebiyassine-4ssa7-gestionprojets-frontend:1.0
   kubectl apply -f k8s/namespace.yaml
   ```
4. Créer deux Secrets **locaux** (ne jamais les commiter), avec les clés suivantes :
   - mysql-secret : MYSQL_DATABASE=springdb, MYSQL_USER=spring, MYSQL_PASSWORD et MYSQL_ROOT_PASSWORD.
   - spring-secret : SPRING_DATASOURCE_USERNAME=spring, SPRING_DATASOURCE_PASSWORD (la même valeur que MYSQL_PASSWORD).
5. `kubectl apply -f k8s/mysql-deployment.yaml` puis attendre `kubectl rollout status deployment/mysql -n devops`.
6. `kubectl apply -f k8s/spring-deployment.yaml` puis `kubectl apply -f k8s/frontend-deployment.yaml`.
7. Vérifier `kubectl get pods,svc,pvc -n devops`, puis `minikube service frontend-service -n devops --url`.
8. Pour port forwarding depuis Windows : `kubectl port-forward -n devops svc/frontend-service 4301:80`.

Le PV conserve les données MySQL; le Service ClusterIP reste interne. ConfigMap contient l'URL JDBC, les Secrets contiennent les identifiants; base64 n'est pas du chiffrement.