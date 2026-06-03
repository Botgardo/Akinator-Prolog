import atexit
import signal
from flask import Flask, request, jsonify, render_template
from pyswip import Prolog

app = Flask(__name__)
prolog = Prolog()
prolog.consult("main.pl")
list(prolog.query("cargar_base"))

def cerrar_prolog():
    try:
        list(prolog.query("halt"))
    except:
        pass

atexit.register(cerrar_prolog)

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/nodo/<id>")
def get_nodo(id):
    # Intentar convertir a entero si es posible
    try:
        id = int(id)
    except ValueError:
        pass

    # Verificar si es personaje (hoja)
    resultados = list(prolog.query(f"personaje({id}, Nombre)"))
    if resultados:
        return jsonify({
            "tipo": "hoja",
            "nombre": resultados[0]["Nombre"]
        })

    # Verificar si es nodo interno (pregunta)
    resultados = list(prolog.query(f"nodo({id}, Pregunta, HijoSi, HijoNo)"))
    if resultados:
        r = resultados[0]
        return jsonify({
            "tipo": "nodo",
            "pregunta": r["Pregunta"],
            "hijo_si": r["HijoSi"],
            "hijo_no": r["HijoNo"]
        })

    return jsonify({"error": "Nodo no encontrado"}), 404

@app.route("/aprender", methods=["POST"])
def aprender():
    data = request.json
    id_hoja  = data["id_hoja"]
    nombre   = data["nombre"].replace("'", "\\'")
    pregunta = data["pregunta"].replace("'", "\\'")

    list(prolog.query(
        f"expandir_arbol({id_hoja}, '{nombre}', '{pregunta}')"
    ))
    return jsonify({"ok": True})

if __name__ == "__main__":
    app.run(debug=True, use_reloader=False, threaded=False)