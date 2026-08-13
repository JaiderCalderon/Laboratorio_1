// ==========================================================================
//  SIMULADOR DE MAQUINA DE VON NEUMANN  -  PSeInt
//  Arquitectura clasica: memoria unificada (programa + datos), ciclo
//  Fetch -> Decode -> Execute controlado por una Unidad de Control simple.
//
//  Memoria: 16 celdas de 8 bits.
//  Palabra de instruccion:  4 bits codigo de operacion + 4 bits direccion
//            +------+------+
//            | codop| dir  |
//            +------+------+
//
//  ALU con un solo acumulador:   ACUM <- ACUM (op) RegALU
//
//  NOTA INDICES: se declara RAM[17] y se accede como RAM[direccion+1]
//  para que funcione sin importar si PSeInt indexa arreglos desde 0 o 1.
//
//  MENU: el usuario solo elige uno de 4 programas PRECARGADOS. Cada
//  programa combina mas de una instruccion de la ALU (igual que en el
//  simulador de referencia), no una operacion aislada.
// ==========================================================================

Algoritmo SimuladorMVN

	// ---------------- MEMORIA PRINCIPAL ----------------
	Definir RAM Como Entero
	Dimension RAM[17]

	// ---------------- REGISTROS DE LA CPU ----------------
	Definir CP Como Entero            // Contador de Programa (Program Counter)
	Definir RegInstr Como Entero      // Registro de Instruccion
	Definir RegDir Como Entero        // Registro de Direcciones (MAR)
	Definir RegDatos Como Entero      // Registro de Datos       (MDR)
	Definir RegALU Como Entero        // Entrada de la ALU
	Definir ACUM Como Entero          // Acumulador
	Definir overflow Como Entero      // Bandera de acarreo / prestamo

	// ---------------- AUXILIARES ----------------
	Definir codop, dir, resultado Como Entero
	Definir paso, j, palabra Como Entero
	Definir detener Como Logico

	// ---------------- MENU ----------------
	Definir opcion Como Entero
	Definir seguir Como Logico
	Definir descripcion Como Cadena

	// ---------------- JUEGO DE INSTRUCCIONES ----------------
	Definir OP_SUMA, OP_RESTA, OP_AND, OP_OR Como Entero
	Definir OP_CARGAR, OP_GUARDAR, OP_PARAR Como Entero

	OP_SUMA    <- 0     // 0000   ACUM <- ACUM + RAM[dir]
	OP_RESTA   <- 1     // 0001   ACUM <- ACUM - RAM[dir]
	OP_AND     <- 4     // 0100   ACUM <- ACUM AND RAM[dir]
	OP_OR      <- 5     // 0101   ACUM <- ACUM OR  RAM[dir]
	OP_CARGAR  <- 11    // 1011   ACUM <- RAM[dir]
	OP_GUARDAR <- 12    // 1100   RAM[dir] <- ACUM
	OP_PARAR   <- 15    // 1111   detiene la maquina

	seguir <- Verdadero

	// ======================================================================
	//  BUCLE PRINCIPAL DEL MENU
	// ======================================================================
	Mientras seguir Hacer

		Escribir ""
		Escribir "=========================================================="
		Escribir "   INFORMACION DE INSTRUCCIONES"
		Escribir "=========================================================="
		Escribir " Inst   Codop   Comentario"
		Escribir " 0000    +      Suma"
		Escribir " 0001    -      Resta"
		Escribir " 0100    &      Operador AND"
		Escribir " 0101    |      Operador OR"
		Escribir " 1011    C      Cargar de memoria"
		Escribir " 1100    M      Mover a memoria"
		Escribir " 1111    .      Finalizar"
		Escribir "=========================================================="
		Escribir "   PROGRAMAS PRECARGADOS"
		Escribir "=========================================================="
		Escribir " 1) SUMA    ->  45 + 30 = 75"
		Escribir " 2) RESTA   ->  100 - 150 = OVERFLOW (complemento a 2)"
		Escribir " 3) AND     ->  (12 + 3) AND 15 = 15"
		Escribir " 4) OR      ->  (50 - 20) OR 5 = 31"
		Escribir " 5) Salir"
		Escribir "=========================================================="
		Escribir "Seleccione una opcion: "
		Leer opcion

		Si opcion = 5 Entonces

			seguir <- Falso
			Escribir "Fin de la simulacion. Hasta luego."

		SiNo

			Si opcion < 1 O opcion > 4 Entonces

				Escribir "!! Opcion invalida. Intente de nuevo."

			SiNo

				// ==============================================================
				//  ENSAMBLAJE DEL PROGRAMA PRECARGADO EN MEMORIA
				//  dir 9..11 = datos ; dir 15 = resultado (R)
				//  dir 0..4  = programa
				// ==============================================================

				Para j <- 1 Hasta 16 Con Paso 1 Hacer
					RAM[j] <- 0
				FinPara

				Segun opcion Hacer

					1:
						// ---- SUMA:  45 + 30 = 75 ----
						descripcion <- "SUMA:  45 + 30"
						RAM[10] <- 45   // dir  9 : A
						RAM[11] <- 30   // dir 10 : B

						RAM[1] <- OP_CARGAR  * 16 + 9    // 0 : CARGAR M[9]  (45)
						RAM[2] <- OP_SUMA    * 16 + 10   // 1 : SUMA   M[10] (30)
						RAM[3] <- OP_GUARDAR * 16 + 15   // 2 : GUARDAR M[15] (R)
						RAM[4] <- OP_PARAR   * 16 + 0    // 3 : PARAR

					2:
						// ---- RESTA:  100 - 150 = OVERFLOW ----
						descripcion <- "RESTA:  100 - 150 (overflow esperado)"
						RAM[10] <- 100  // dir  9 : A
						RAM[11] <- 150  // dir 10 : B

						RAM[1] <- OP_CARGAR  * 16 + 9    // 0 : CARGAR M[9]  (100)
						RAM[2] <- OP_RESTA   * 16 + 10   // 1 : RESTA  M[10] (150)
						RAM[3] <- OP_GUARDAR * 16 + 15   // 2 : GUARDAR M[15] (R)
						RAM[4] <- OP_PARAR   * 16 + 0    // 3 : PARAR

					3:
						// ---- AND combinado:  (12 + 3) AND 15 = 15 ----
						descripcion <- "AND:  (12 + 3) AND 15"
						RAM[10] <- 12   // dir  9 : A
						RAM[11] <- 3    // dir 10 : B
						RAM[12] <- 15   // dir 11 : mascara AND

						RAM[1] <- OP_CARGAR  * 16 + 9    // 0 : CARGAR M[9]  (12)
						RAM[2] <- OP_SUMA    * 16 + 10   // 1 : SUMA   M[10] (3)
						RAM[3] <- OP_AND     * 16 + 11   // 2 : AND    M[11] (15)
						RAM[4] <- OP_GUARDAR * 16 + 15   // 3 : GUARDAR M[15] (R)
						RAM[5] <- OP_PARAR   * 16 + 0    // 4 : PARAR

					4:
						// ---- OR combinado:  (50 - 20) OR 5 = 31 ----
						descripcion <- "OR:  (50 - 20) OR 5"
						RAM[10] <- 50   // dir  9 : A
						RAM[11] <- 20   // dir 10 : B
						RAM[12] <- 5    // dir 11 : mascara OR

						RAM[1] <- OP_CARGAR  * 16 + 9    // 0 : CARGAR M[9]  (50)
						RAM[2] <- OP_RESTA   * 16 + 10   // 1 : RESTA  M[10] (20)
						RAM[3] <- OP_OR      * 16 + 11   // 2 : OR     M[11] (5)
						RAM[4] <- OP_GUARDAR * 16 + 15   // 3 : GUARDAR M[15] (R)
						RAM[5] <- OP_PARAR   * 16 + 0    // 4 : PARAR

				FinSegun

				// ==========================================================
				//  ESTADO INICIAL DE LA CPU
				// ==========================================================

				CP <- 0
				RegInstr <- 0
				RegDir <- 0
				RegDatos <- 0
				RegALU <- 0
				ACUM <- 0
				overflow <- 0
				detener <- Falso
				paso <- 0

				Escribir ""
				Escribir "=========================================================="
				Escribir " Programa seleccionado: ", descripcion
				Escribir "=========================================================="
				Escribir " ESTADO DE LA MEMORIA - ANTES DE EJECUTAR"
				Escribir "=========================================================="
				Escribir " Dir   Contenido    codop   dir"
				Para j <- 0 Hasta 15 Con Paso 1 Hacer
					palabra <- RAM[j + 1]
					Escribir "  ", j, "     ", ABinario(palabra, 8), "    ", ABinario(trunc(palabra / 16), 4), "    ", ABinario(palabra MOD 16, 4)
				FinPara

				// ==========================================================
				//  CICLO DE INSTRUCCION (FETCH - DECODE - EXECUTE)
				// ==========================================================

				Mientras NO detener Hacer

					Si CP < 0 O CP > 15 Entonces
						Escribir ""
						Escribir "!! El Contador de Programa salio del rango de memoria. Se detiene."
						detener <- Verdadero
					SiNo
						paso <- paso + 1
						Escribir ""
						Escribir "===== Paso ", paso, " ====================================="

						// ------------------ FASE 1: BUSQUEDA (FETCH) ------------------

						RegDir <- CP
						Escribir "  [1] CP -> RegDireccion         RegDir   = ", ABinario(RegDir, 4), "   (dir ", RegDir, ")"

						RegDatos <- RAM[RegDir + 1]
						Escribir "  [2] Memoria -> RegDatos        RegDatos = ", ABinario(RegDatos, 8)

						RegInstr <- RegDatos
						Escribir "  [3] RegDatos -> RegInstruccion RegInstr = ", ABinario(RegInstr, 8)

						// ------------------ FASE 2: DECODIFICACION ------------------

						codop <- trunc(RegInstr / 16)
						dir   <- RegInstr MOD 16
						Escribir "  [4] Decodificador              codop = ", ABinario(codop, 4), " (", Mnemonico(codop), ")   dir = ", ABinario(dir, 4), " (", dir, ")"

						CP <- CP + 1
						Escribir "  [5] CP <- CP + 1               CP = ", CP

						// ------------------ FASE 3: EJECUCION ------------------

						Si codop = OP_PARAR Entonces

							Escribir "  [6] Unidad de Control: fin del programa."
							detener <- Verdadero

						SiNo
							Si codop = OP_GUARDAR Entonces

								// Escritura: el acumulador viaja hacia la memoria
								RegDir <- dir
								Escribir "  [6] dir(RI) -> RegDireccion    RegDir   = ", ABinario(RegDir, 4)

								RegDatos <- ACUM
								Escribir "  [7] Acumulador -> RegDatos     RegDatos = ", ABinario(RegDatos, 8)

								RAM[RegDir + 1] <- RegDatos
								Escribir "  [8] RegDatos -> Memoria[", RegDir, "]"

							SiNo

								// Lectura: el operando viaja hacia la ALU
								RegDir <- dir
								Escribir "  [6] dir(RI) -> RegDireccion    RegDir   = ", ABinario(RegDir, 4)

								RegDatos <- RAM[RegDir + 1]
								Escribir "  [7] Memoria -> RegDatos        RegDatos = ", ABinario(RegDatos, 8)

								RegALU <- RegDatos
								Escribir "  [8] RegDatos -> RegALU         RegALU   = ", ABinario(RegALU, 8)

								Escribir "  [9] ALU: ", ABinario(ACUM, 8), "  ", Mnemonico(codop), "  ", ABinario(RegALU, 8)

								// El codop debe ir como literal: PSeInt no admite
								// variables como etiqueta de un Segun.
								Segun codop Hacer
									11:
										// CARGAR: la ALU deja pasar el operando al acumulador
										ACUM <- RegALU
										overflow <- 0
									0:
										// SUMA de 8 bits con deteccion de acarreo
										resultado <- ACUM + RegALU
										Si resultado > 255 Entonces
											overflow <- 1
											resultado <- resultado - 256
										SiNo
											overflow <- 0
										FinSi
										ACUM <- resultado
									1:
										// RESTA de 8 bits: complemento a 2 si es negativa
										resultado <- ACUM - RegALU
										Si resultado < 0 Entonces
											overflow <- 1
											resultado <- resultado + 256
										SiNo
											overflow <- 0
										FinSi
										ACUM <- resultado
									4:
										ACUM <- BitAND(ACUM, RegALU)
										overflow <- 0
									5:
										ACUM <- BitOR(ACUM, RegALU)
										overflow <- 0
									De Otro Modo:
										Escribir "  !! Codigo de operacion no implementado. Se detiene."
										detener <- Verdadero
								FinSegun

								Si NO detener Entonces
									Escribir "      => Acumulador = ", ABinario(ACUM, 8), "  (", ACUM, ")    overflow = ", overflow
								FinSi

							FinSi
						FinSi
					FinSi
				FinMientras

				// ==========================================================
				//  ESTADO FINAL
				// ==========================================================

				Escribir ""
				Escribir "=========================================================="
				Escribir " ESTADO DE LA MEMORIA - DESPUES DE EJECUTAR"
				Escribir "=========================================================="
				Escribir " Dir   Contenido    codop   dir"
				Para j <- 0 Hasta 15 Con Paso 1 Hacer
					palabra <- RAM[j + 1]
					Escribir "  ", j, "     ", ABinario(palabra, 8), "    ", ABinario(trunc(palabra / 16), 4), "    ", ABinario(palabra MOD 16, 4)
				FinPara

				Escribir ""
				Escribir " Programa ejecutado : ", descripcion
				Escribir " Acumulador final   : ", ABinario(ACUM, 8), "  (", ACUM, ")"
				Escribir " Overflow           : ", overflow
				Escribir " Pasos ejecutados   : ", paso

			FinSi
		FinSi
	FinMientras

FinAlgoritmo


// ==========================================================================
//  SUBPROCESOS DE APOYO
//  PSeInt no tiene operadores bit a bit nativos: se simulan recorriendo
//  los 8 bits de cada palabra con pesos 1,2,4,...,128.
// ==========================================================================

// AND bit a bit entre dos palabras de 8 bits
SubProceso r <- BitAND(p, q)
	Definir r Como Entero
	Definir k, peso, bx, bq Como Entero
	r <- 0
	peso <- 1
	Para k <- 0 Hasta 7 Con Paso 1 Hacer
		bx <- trunc(p / peso) MOD 2
		bq <- trunc(q / peso) MOD 2
		Si bx = 1 Y bq = 1 Entonces
			r <- r + peso
		FinSi
		peso <- peso * 2
	FinPara
FinSubProceso


// OR bit a bit entre dos palabras de 8 bits
SubProceso r <- BitOR(p, q)
	Definir r Como Entero
	Definir k, peso, bx, bq Como Entero
	r <- 0
	peso <- 1
	Para k <- 0 Hasta 7 Con Paso 1 Hacer
		bx <- trunc(p / peso) MOD 2
		bq <- trunc(q / peso) MOD 2
		Si bx = 1 O bq = 1 Entonces
			r <- r + peso
		FinSi
		peso <- peso * 2
	FinPara
FinSubProceso


// Convierte un entero a texto binario de nbits digitos
SubProceso cad <- ABinario(valor, nbits)
	Definir cad Como Cadena
	Definir k, b, peso Como Entero
	cad <- ""
	peso <- 1
	Para k <- 1 Hasta nbits - 1 Con Paso 1 Hacer
		peso <- peso * 2
	FinPara
	Para k <- 1 Hasta nbits Con Paso 1 Hacer
		b <- trunc(valor / peso) MOD 2
		cad <- Concatenar(cad, ConvertirATexto(b))
		peso <- trunc(peso / 2)
	FinPara
FinSubProceso


// Nombre mnemonico de un codigo de operacion
SubProceso nom <- Mnemonico(c)
	Definir nom Como Cadena
	Segun c Hacer
		0:
			nom <- "SUMA"
		1:
			nom <- "RESTA"
		4:
			nom <- "AND"
		5:
			nom <- "OR"
		11:
			nom <- "CARGAR"
		12:
			nom <- "GUARDAR"
		15:
			nom <- "PARAR"
		De Otro Modo:
			nom <- "?"
	FinSegun
FinSubProceso
