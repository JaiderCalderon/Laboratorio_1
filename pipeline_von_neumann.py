"""
SISTEMA 2 - Propuesta de optimizacion: PIPELINE DE 2 ETAPAS
-------------------------------------------------------------
Reutiliza el mismo modelo de maquina de acumulador del Sistema 1
(PSeInt), pero en vez de ejecutar cada instruccion de forma
totalmente secuencial (Fetch -> Decode -> Execute, uno detras
de otro), se propone solapar (pipeline) la busqueda/decodificacion
de una instruccion con la ejecucion de la instruccion anterior.

Se ejecuta el MISMO programa (45 + 30 = 75) de dos formas y se
comparan los ciclos de reloj que toma cada una.
"""

# ------------------------------------------------------------------
# Juego de instrucciones (mismo formato que el Sistema 1 en PSeInt)
# ------------------------------------------------------------------
OP_SUMA, OP_RESTA, OP_AND, OP_OR = 0, 1, 4, 5
OP_CARGAR, OP_GUARDAR, OP_PARAR = 11, 12, 15

MNEMONICOS = {
    OP_SUMA: "SUMA", OP_RESTA: "RESTA", OP_AND: "AND", OP_OR: "OR",
    OP_CARGAR: "CARGAR", OP_GUARDAR: "GUARDAR", OP_PARAR: "PARAR",
}

# Memoria: direcciones de datos
memoria = {9: 45, 10: 30, 15: 0}   # 9=A  10=B  15=Resultado

# Programa: mismo que "SUMA: 45 + 30" del sistema en PSeInt
programa = [
    (OP_CARGAR, 9),    # 0: CARGAR M[9]   (A=45)
    (OP_SUMA, 10),     # 1: SUMA   M[10]  (B=30)
    (OP_GUARDAR, 15),  # 2: GUARDAR M[15] (R)
    (OP_PARAR, 0),     # 3: PARAR
]


def texto_instr(instr):
    codop, dir_ = instr
    return f"{MNEMONICOS[codop]} {dir_}"


# ------------------------------------------------------------------
# 1) EJECUCION SECUENCIAL (como el Sistema 1): 3 ciclos por instruccion
#    (Fetch, Decode, Execute uno detras de otro, sin solapar nada)
# ------------------------------------------------------------------
def ejecutar_secuencial(programa):
    print("\n" + "=" * 60)
    print(" MODO SECUENCIAL (sin pipeline)")
    print("=" * 60)
    ciclo = 0
    for i, instr in enumerate(programa):
        ciclo += 1
        print(f" Ciclo {ciclo:2d}: FETCH   -> instruccion {i} ({texto_instr(instr)})")
        ciclo += 1
        print(f" Ciclo {ciclo:2d}: DECODE  -> instruccion {i}")
        ciclo += 1
        print(f" Ciclo {ciclo:2d}: EXECUTE -> instruccion {i}")
    print(f"\n Total de ciclos (secuencial): {ciclo}")
    return ciclo


# ------------------------------------------------------------------
# 2) EJECUCION CON PIPELINE DE 2 ETAPAS: FD (Fetch+Decode) y EX (Execute)
#    Mientras se ejecuta la instruccion i, ya se busca/decodifica la i+1.
# ------------------------------------------------------------------
def ejecutar_pipeline(programa):
    print("\n" + "=" * 60)
    print(" MODO PIPELINE (2 etapas: FETCH+DECODE / EXECUTE)")
    print("=" * 60)
    n = len(programa)
    total_ciclos = n + 1   # formula clasica de pipeline sin burbujas: n + (etapas - 1)

    print(f"{'Ciclo':<7}{'Etapa FD':<20}{'Etapa EX':<20}")
    for ciclo in range(1, total_ciclos + 1):
        idx_fd = ciclo - 1          # instruccion que entra a FD en este ciclo
        idx_ex = ciclo - 2          # instruccion que entra a EX en este ciclo

        texto_fd = texto_instr(programa[idx_fd]) if 0 <= idx_fd < n else "-"
        texto_ex = texto_instr(programa[idx_ex]) if 0 <= idx_ex < n else "-"

        print(f"{ciclo:<7}{texto_fd:<20}{texto_ex:<20}")

    print(f"\n Total de ciclos (pipeline): {total_ciclos}")
    return total_ciclos


# ------------------------------------------------------------------
# 3) EJECUCION FUNCIONAL: calcula el resultado real (para mostrar que
#    el resultado no cambia, solo el tiempo que toma obtenerlo)
# ------------------------------------------------------------------
def ejecutar_funcional(programa, memoria):
    acum = 0
    for codop, dir_ in programa:
        if codop == OP_PARAR:
            break
        if codop == OP_CARGAR:
            acum = memoria[dir_]
        elif codop == OP_SUMA:
            acum += memoria[dir_]
        elif codop == OP_RESTA:
            acum -= memoria[dir_]
        elif codop == OP_AND:
            acum &= memoria[dir_]
        elif codop == OP_OR:
            acum |= memoria[dir_]
        elif codop == OP_GUARDAR:
            memoria[dir_] = acum
    return acum


# ------------------------------------------------------------------
# PROGRAMA PRINCIPAL
# ------------------------------------------------------------------
if __name__ == "__main__":
    resultado = ejecutar_funcional(programa, dict(memoria))
    print(f"Resultado de la operacion (45 + 30): {resultado}")

    ciclos_secuencial = ejecutar_secuencial(programa)
    ciclos_pipeline = ejecutar_pipeline(programa)

    ahorro = ciclos_secuencial - ciclos_pipeline
    porcentaje = (ahorro / ciclos_secuencial) * 100

    print("\n" + "=" * 60)
    print(" COMPARACION FINAL")
    print("=" * 60)
    print(f" Ciclos modo secuencial : {ciclos_secuencial}")
    print(f" Ciclos modo pipeline   : {ciclos_pipeline}")
    print(f" Ciclos ahorrados       : {ahorro}  ({porcentaje:.1f}% mas rapido)")
