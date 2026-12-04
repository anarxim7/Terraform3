### Задание 1
Перейдите в каталог src. Скачайте все необходимые зависимости, использованные в проекте.

Изучите файл .gitignore. В каком terraform-файле, согласно этому .gitignore, допустимо сохранить личную, секретную информацию (логины, пароли, ключи, токены итд)?

Выполните код проекта. Найдите в state-файле секретное содержимое созданного ресурса random_password, пришлите в качестве ответа конкретный ключ и его значение.

Раскомментируйте блок кода, примерно расположенный на строчках 29–42 файла main.tf. Выполните команду terraform validate. Объясните, в чём заключаются намеренно допущенные ошибки. Исправьте их.

Выполните код. В качестве ответа приложите: исправленный фрагмент кода и вывод команды docker ps.

Замените имя docker-контейнера в блоке кода на hello_world. Не перепутайте имя контейнера и имя образа. Мы всё ещё продолжаем использовать name = "nginx:latest". Выполните команду terraform apply -auto-approve. Объясните своими словами, в чём может быть опасность применения ключа -auto-approve. Догадайтесь или нагуглите зачем может пригодиться данный ключ? В качестве ответа дополнительно приложите вывод команды docker ps.

Уничтожьте созданные ресурсы с помощью terraform. Убедитесь, что все ресурсы удалены. Приложите содержимое файла terraform.tfstate.

Объясните, почему при этом не был удалён docker-образ nginx:latest. Ответ ОБЯЗАТЕЛЬНО НАЙДИТЕ В ПРЕДОСТАВЛЕННОМ КОДЕ, а затем ОБЯЗАТЕЛЬНО ПОДКРЕПИТЕ строчкой из документации terraform провайдера docker. (ищите в классификаторе resource docker_image)

#### Решение 1
![Terraform-version.png](img/Terraform-version.png) 

Согласно файлу секретную информацию можно хранить в personal.auto.tfvars
Ключ: result = KOSf105PM1z1kIAX
![Fails.png](img/Fails.png) 


resource "docker_image" { необходимо поменять на resource "docker_image" "nginx" { так как объявлению ресурса нужны тип и локальное имя.

resource "docker_container" "1nginx" меняем на resource "docker_container" "nginx" так как имя должно начинаться с буквы или подчеркивания

## Исправленный блок Docker

```hcl
resource "docker_image" "nginx" {
  name         = "nginx:latest"
  keep_locally = true
}

resource "docker_container" "nginx" {
  image = docker_image.nginx.image_id
  name  = "hello_world"

  ports {
    internal = 80
    external = 9090
  }
}
```


![PS1.png](img/PS1.png) 


Ключ -auto-approve пропускает запрос на подтверждение. Если в плане по ошибке оказалось удаление или пересоздание ресурса, Terraform выполнит его без паузы в течение которой можно было бы заметить данную проблему.
![PS2.png](img/PS2.png) 


В исходном docker_image указано keep_locally = true. При уничтожении ресурса Terraform убирает его из state, а провайдер сохраняет образ в локальном хранилище Docker. docker_image: «If true, then the Docker image won't be deleted on destroy operation.»
![After_destroy.png](img/After_destroy.png) 

