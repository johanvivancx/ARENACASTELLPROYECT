from datetime import datetime
from abc import ABC, abstractmethod

# Abstracción y Encapsulamiento
class Usuario:
    def __init__(self, id_usuario, nombre, cedula, correo, telefono, rol='CLIENTE'):
        self._id_usuario = id_usuario
        self.nombre = nombre
        self.cedula = cedula
        self.correo = correo
        self.telefono = telefono
        self._rol = rol # Encapsulamiento parcial
        self.__password_hash = None # Encapsulamiento estricto
    
    def get_id(self):
        return self._id_usuario
        
    def get_rol(self):
        return self._rol
        
    def set_password(self, hashed_password):
        self.__password_hash = hashed_password
        
    def check_password(self, hashed_password):
        return self.__password_hash == hashed_password

# Herencia
class Administrador(Usuario):
    def __init__(self, id_usuario, nombre, cedula, correo, telefono):
        super().__init__(id_usuario, nombre, cedula, correo, telefono, rol='ADMIN')
        
    def auditar_reservas(self):
        return "Auditando reservas como administrador..."

class Cliente(Usuario):
    def __init__(self, id_usuario, nombre, cedula, correo, telefono):
        super().__init__(id_usuario, nombre, cedula, correo, telefono, rol='CLIENTE')

# Clase Abstracta base (Herencia y Polimorfismo)
class ServicioArena(ABC):
    def __init__(self, id_servicio, fecha_registro):
        self.id_servicio = id_servicio
        self.fecha_registro = fecha_registro

    @abstractmethod
    def calcular_costo(self):
        pass

    def generar_recibo(self):
        return f"Recibo #{self.id_servicio} - Total: ${self.calcular_costo():.2f}"

# Implementaciones polimórficas
class InscripcionSuperChaca(ServicioArena):
    def __init__(self, id_servicio, fecha_registro, es_primer_mes=True):
        super().__init__(id_servicio, fecha_registro)
        self.es_primer_mes = es_primer_mes

    def calcular_costo(self):
        if self.es_primer_mes:
            # 80 inscripción incluye primer mes, torneos, uniforme
            return 80.00
        else:
            # 50 mensualidad regular
            return 50.00

class InscripcionTorneo(ServicioArena):
    def __init__(self, id_servicio, fecha_registro, costo_torneo):
        super().__init__(id_servicio, fecha_registro)
        self.costo_torneo = costo_torneo

    def calcular_costo(self):
        return float(self.costo_torneo)

class ReservaCancha(ServicioArena):
    def __init__(self, id_servicio, fecha_registro, horas):
        super().__init__(id_servicio, fecha_registro)
        self.horas = horas
        self.precio_por_hora = 25.00 # Asumiendo precio base por hora

    def calcular_costo(self):
        return self.horas * self.precio_por_hora
