# README.md

## ✅ Konfiguracja Docker Engine – `cgroupns` dla poprawnego działania Nexusa (systemd)

Aby Nexus działał poprawnie jako `systemd` wewnątrz kontenera, na poziomie silnika Docker należy ustawić domyślny tryb przestrzeni nazw cgroups na `host`.

### 1. Edycja konfiguracji Docker Engine

Edytujemy:

sudo nano /etc/docker/daemon.json

Dodajemy:

{
  "default-cgroupns-mode": "host"
}

Restart Dockera:

sudo systemctl restart docker


---

## ✅ Dlaczego mapujemy `/var/run/docker.sock:/var/run/docker.sock`?

`docker.sock` to gniazdo Unix, przez które procesy komunikują się z Docker daemonem na hoście.

Po zamontowaniu:

- kontener może **budować**, **startować** i **zatrzymywać** inne kontenery,
- Jenkins / GitLab CI / Portainer mogą wykonywać operacje Dockera.

To kluczowe, gdy Jenkins ma budować obrazy w pipeline’ach.


---

## ✅ Systemd w kontenerach – dlaczego było z tym tyle problemów?

Chciałem, aby całe środowisko działało w Dockerze jako „prawdziwe” systemd (typu Tomcat jako usługa, Jenkins jako usługa).  
To jednak wymaga:

- ustawienia cgroups (`default-cgroupns-mode=host`),
- uruchamiania kontenera z **privileged: true**,
- dodania odpowiednich **mountów systemowych**,
- użycia obrazu wspierającego systemd.

Dopiero wtedy systemd działa poprawnie.  
Niestety — konfiguracja tego okazała się bardzo czasochłonna i skomplikowana, stąd część prac nie została ukończona.


---

## ✅ Pliki `.service` (Tomcat / inne)

W repo znajdują się pliki:

- `tomcat.service`
- inne `.service`

Te pliki były przygotowane do sytuacji, w której Tomcat miał uruchamiać się jako usługa systemd **wewnątrz kontenera**.

Nie zdążyłem jednak tego w pełni skonfigurować, dlatego Tomcat działa w wersji uproszczonej, a nie jako usługa systemd.


---

## ✅ Jenkins – automatyczna instalacja pluginów (plugins.txt)

W katalogu Jenkins znajduje się:

plugins.txt

Plan był taki, aby:

- wszystkie pluginy instalowały się automatycznie,
- podczas startu kontenera Jenkins pobierał je automatycznie.

Niestety:

- Jenkins nie był w stanie pobrać pluginów,  
- powodem był **brak certyfikatu SSL**,  
- aby to naprawić musiałbym wygenerować certyfikat i dodać go do repo jako trusted.

Dlatego instalacja pluginów nie działa automatycznie.


---

## ✅ Co chciałem osiągnąć?

Moim celem było:

- przygotować cały projekt tak, aby dało się go uruchomić **jedną komendą**:

docker compose up --build 

- oraz aby wszystko działało jako usługi systemd wewnątrz kontenerów,
- a konfiguracja Jenkins była w pełni zautomatyzowana przez JCasC + plugins.txt,
- i żeby projekt można było wrzucić w 100% gotowy na GitHuba.

Niestety brakło mi czasu, więc część rzeczy została w połowie lub w formie szkiców.


---

## ✅ Podstawowe komendy do odbudowy środowiska

Usunięcie kontenerów i wolumenów:

docker compose down -v --remove-orphans

Czyszczenie zbędnych danych Dockera:

docker system prune -f

Budowa projektu:

docker compose up --build -d

⏱ Całość buduje się ok. **2000 sekund**.
po tym buildzie mamy wszystkie obrazy w wersji podstawowej gotowej do konfiguracji


---

## ✅ Dostęp do usług

Jenkins: http://localhost:8085 
Nexus: http://localhost:8081
Tomcat test: http://localhost:8082 
Tomcat prod: http://localhost:8080


---


## ✅ Makefile – niespełnione plany

Makefile pozwala:

- zamienić długie i skomplikowane komendy w proste skróty,
- np. zamiast:

docker compose down -v --remove-orphans  
docker system prune -f  
docker compose up --build -d

można mieć:

make rebuild

Makefile to narzędzie automatyzacji — szczególnie przydatne przy:

- budowaniu obrazów,
- uruchamianiu środowiska,
- czyszczeniu,
- wykonaniu sekwencji operacji jednym poleceniem.

Planowałem dodać Makefile, aby wszystko uprościć, ale także tego nie zdążyłem dopracować.


---
