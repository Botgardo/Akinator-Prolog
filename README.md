me · MD
# Akinator Prolog
 
Sistema tipo Akinator implementado con un árbol binario de decisión en Prolog. El programa hace preguntas de sí/no para adivinar un personaje y aprende nuevos personajes cuando falla, expandiendo su base de conocimiento automáticamente.
 
Proyecto desarrollado para la materia de Inteligencia Artificial.
 
---
 
## Tecnologías
 
- **SWI-Prolog** — lógica del árbol binario y base de conocimiento
- **Python / Flask** — servidor web intermedio
- **pyswip** — puente entre Python y Prolog
- **HTML / CSS / JavaScript** — interfaz web
---
 
## Requisitos previos
 
- [SWI-Prolog](https://www.swi-prolog.org/Download.html) instalado y en el PATH del sistema
- Python 3.x
- pip
---
 
## Instalación
 
1. Clona el repositorio:
```bash
git clone https://github.com/Botgardo/Akinator-Prolog
cd akinator
```
 
2. Instala las dependencias de Python:
```bash
pip install -r requirements.txt
```
 
---
 
## Uso
 
Ejecuta el servidor Flask:
 
```bash
python app.py
```
 
Abre el navegador en `http://localhost:5000` y comienza a jugar.
 
---
 
## Estructura del proyecto
 
```
akinator/
├── main.pl           # Árbol binario y lógica en Prolog
├── app.py            # Servidor Flask + endpoints
├── requirements.txt  # Dependencias Python
├── templates/
│   └── index.html    # Interfaz web
└── README.md
```
 
> `base.pl` se genera automáticamente al aprender un personaje nuevo y no se incluye en el repositorio.
 
---
 
## Cómo funciona
 
El sistema representa el conocimiento como un árbol binario donde:
 
- Los **nodos internos** contienen una pregunta de sí/no
- Las **hojas** contienen el nombre de un personaje
Cuando el sistema falla al adivinar, le pide al usuario el nombre del personaje correcto y una pregunta que lo distinga. Con esa información expande el árbol y guarda el nuevo estado en `base.pl` para que persista entre sesiones.
 
---
 
## Ejemplo de flujo
 
```
¿Es un personaje de ficción?  → sí
¿Es un superhéroe?            → sí
¡Creo que es Spider-Man!
¿Estoy en lo correcto?        → no
 
¿Quién era el personaje? Batman
¿Qué pregunta distingue a Batman de Spider-Man?
¿Tiene capa?
 
¡Aprendido! Lo recordaré para la próxima.
```