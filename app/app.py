import os
import psycopg2
from flask import Flask, render_template, request, flash, redirect, url_for, session

app = Flask(__name__)
app.secret_key = 'arena_castell_super_secreta'

# ==========================================
# RUTAS PRINCIPALES Y NAVEGACIÓN
# ==========================================
@app.route('/')
def index():
    return render_template('index.html')

@app.route('/confirmacion')
def confirmacion():
    return render_template('confirmacion.html')

@app.route('/pagos', methods=['GET', 'POST'])
def pagos():
    if request.method == 'POST':
        return redirect(url_for('confirmacion'))
    return render_template('pagos.html')

# ==========================================
# FLUJO 1: TORNEOS
# ==========================================
@app.route('/torneos')
def torneos():
    return render_template('torneos.html')

@app.route('/informacion_torneos_pago', methods=['GET', 'POST'])
def informacion_torneos_pago():
    if request.method == 'POST':
        return redirect(url_for('pagos'))
    return render_template('informacion_torneos_pago.html')

# ==========================================
# FLUJO 2: ESCUELA SÚPER CHACA
# ==========================================
@app.route('/super_chaca')
def super_chaca():
    return render_template('super_chaca.html')

@app.route('/informacion_super_chaca', methods=['GET', 'POST'])
def informacion_super_chaca():
    if request.method == 'POST':
        return redirect(url_for('pagos'))
    return render_template('informacion_super_chaca.html')

# ==========================================
# FLUJO 3: RESERVAS DE CANCHA
# ==========================================
@app.route('/reservas')
def reservas():
    return render_template('reservas.html')

@app.route('/informacion_reservas', methods=['GET', 'POST'])
def informacion_reservas():
    if request.method == 'POST':
        return redirect(url_for('pagos'))
    return render_template('informacion_reservas.html')

# ==========================================
# FLUJO 4: USUARIOS Y PERFILES
# ==========================================
@app.route('/iniciar_sesion')
def iniciar_sesion():
    return render_template('iniciar_sesion.html')

@app.route('/registrarse')
def registrarse():
    return render_template('registrarse.html')

@app.route('/olvide_contrasena')
def olvide_contrasena():
    return render_template('olvide_contrasena.html')

@app.route('/mi_perfil')
def mi_perfil():
    return render_template('mi_perfil.html')

@app.route('/mis_reservas_inscripciones')
def mis_reservas_inscripciones():
    return render_template('mis_reservas_inscripciones.html')

if __name__ == '__main__':
    app.run(debug=True, port=5000)