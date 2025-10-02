.data
	nivel: .word 1 #nivel del juego
	victoria: .word 1 #Si va ganando o perdio
	pistas_disponibles: .word 1, 3, 4, 5, 6, 7, 8, 9 #Pistas disponibles
    	pistas_size: .word 8 #Tamaño del arreglo pistas
    	secreto: .word 0 #Numero secreto
    	intento: .word 0 #Numero que se intento
    	divisible: .word 2, 3, 5, 7
    	nueva_linea: .asciiz "\n"
    	max: .word 0
    	error: .asciiz "No conincide\n"
	
	# s1 ARREGLO
	# s2 SECRETO
	
	#Mensajes
	msj_victoria: .asciiz "Felicidades!!! Has ganado el juego"
	msj_derrota: .asciiz "Has perdido. Intentalo otra vez"
	msj_nivel_superado: .asciiz "¡Nivel superado!\n"
	bienvenida_nivel1: .asciiz "\n=== NIVEL 1 ===\nAdivina el número (1-50)\n"
	bienvenida_nivel2: .asciiz "\n=== NIVEL 2 ===\nAdivina el número (1-100)\n"
	bienvenida_nivel3: .asciiz "\n=== NIVEL 3 ===\nAdivina el número (1-500)\n"
	resultado: .asciiz "Ingresa tu respuesta: "
	
	#Mensajes_p1
	msj_p1_1: .asciiz "El numero es menor que "
	msj_p1_2: .asciiz "El numero es mayor que "
	
	#Mensajes_p2
	msj_p2_1: .asciiz "El numero es par \n"
	msj_p2_2: .asciiz "El numero es impar\n"
	
	#Mensajes_p3
	msj_p3_1: .asciiz "El numero es divisible por "
	msj_p3_2: .asciiz "No es divisible por "
	
	#Mensajes_p4
	msj_p4_1: .asciiz "El numero es multiplo de "
	msj_p4_2: .asciiz "No es multiplo de "
	
	#Mensaje_p5
	msj_p5_1: .asciiz "La suma de los digitos es: "
	
	#Mensaje_p6
	msj_p6_1: .asciiz "Cantidad de cifras: "
	
	#Mensajes_p7
	msj_p7_1: .asciiz "No es primo"
	msj_p7_2: .asciiz "Es primo\n"
	
	#Mensaje_p8
	msj_p8_1: .asciiz "El numero termina en "
	
	#Mensajes_p9
	msj_p9_1: .asciiz "Cerca del minimo"
	msj_p9_2: .asciiz "Cerca del maximo"
	msj_p9_3: .asciiz "Cerca del centro del rango"
	
.text
.globl main
main:	
	
	main_loop:
		# Carga el nivel actual y el estado de victoria.
    		# Llama a la función principal del juego 'jugar'.
    		# Guarda el resultado (victoria o derrota).
    		# Si ganó, incrementa el nivel; si no, lo deja igual.
    		lw $t0, nivel
    		lw $t1, victoria

    		jal jugar
    		move $t1, $v0      
    		sw $t1, victoria

    		beq $t1, $zero, verificar_resultado  

    		lw $t0, nivel
    		addi $t0, $t0, 1
    		sw $t0, nivel

	verificar_resultado:
		# Verifica condiciones de fin de juego:
    		# - Si completó los 3 niveles, termina.
    		# - Si perdió, también termina.
    		# Si no, imprime mensaje de nivel superado y repite el bucle.
    		lw $t0, nivel
    		lw $t1, victoria
    		bgt $t0, 3, exit
    		beq $t1, $zero, exit

    		la $a0, msj_nivel_superado
    		li $v0, 4
    		syscall

    		j main_loop

	exit:
		# Final del juego:
		# Muestra mensaje de victoria o derrota según corresponda,
		# y luego termina el programa.
		lw $t0, victoria
		li $v0, 4
		beq $t0, $zero, else_derrota
		la $a0, msj_victoria
		syscall
		j else_finalizar
		
	else_derrota:
		# Mensaje de derrota
		la $a0, msj_derrota
		syscall
		j else_finalizar
		
	else_finalizar:
		# Finaliza el programa
		li $v0,10
		syscall

jugar:
	add $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Reinicia las pistas y carga el nivel actual.
	jal reiniciar_pistas 
	lw $t0, nivel
	
	# Muestra el mensaje de bienvenida correspondiente al nivel actual.
	li $v0, 4
    	beq $t0, 1, print_n1
    	beq $t0, 2, print_n2
    	beq $t0, 3, print_n3

	print_n1:
		
    		la $a0, bienvenida_nivel1
    		syscall
    		j skip_print

	print_n2:
    		la $a0, bienvenida_nivel2
    		syscall
    		j skip_print

	print_n3:
    		la $a0, bienvenida_nivel3
    		syscall

	skip_print:
	
	# Genera un nuevo número secreto según el nivel, si aún no ha sido generado.
	while_j:
	bne $s2, $zero, exitw
	li $t2, 1
	beq $t0, $t2, max1
	li $t2, 2
	beq $t0, $t2, max2
	li $t2, 3
	beq $t0, $t2, max3
	
	exitw:
	
	lw $s3, intento
	# Elimina ciertas pistas si el número secreto es menor que 10.
	li $t2, 10
	bge $s2, $t2, continuar
	li $a0, 3
	jal eliminar_pista_indice
	li $a0, 5
	jal eliminar_pista_indice
	
	# Muestra si el número es par o impar (pista predeterminada).
	continuar:
	jal mostrarParImpar
	# Solicita al usuario un intento de adivinar.
	li $v0, 4
	la $a0, resultado
	syscall
	
	li $v0, 5
	syscall
	
	move $s3, $v0
	sw $s3, intento
	
	# Bucle principal de juego mientras no adivine y aún queden pistas.
	while_j2:
	lw $s4, pistas_size
	beq $s3,$s2, finalizar1
	ble $s4, $zero, finalizar1
	
	lw $a0, max
	jal mostrarPista
	
	# Solicita un nuevo intento.
	li $v0, 4
	la $a0, resultado
	syscall
	
	li $v0, 5
	syscall
	
	move $s3, $v0
	sw $s3, intento
	
	j while_j2
	
	# Finaliza indicando si adivinó o no.
	finalizar1:
	bne $s3, $s2, finalizar2
	lw $ra, 0($sp)
	add $sp, $sp, 4
	li $v0, 1
	jr $ra
	finalizar2:
		lw $ra, 0($sp)
		add $sp, $sp, 4
		li $v0, 0
		jr $ra
	
	# Casos para definir el valor máximo según el nivel actual
	# y generar el número secreto aleatoriamente.
	max1:
		li $a0, 50
		sw $a0, max
		jal numero_aleatorio
		move $s2, $v0
		sw $s2, secreto
		j exitw
	max2:
		li $a0, 100
		sw $a0, max
		jal numero_aleatorio
		move $s2, $v0
		sw $s2, secreto
		j exitw
	max3:
		li $a0, 500
		sw $a0, max
		jal numero_aleatorio
		move $s2, $v0
		sw $s2, secreto
		j exitw
	


mostrarPista: 
	add $sp, $sp, -8
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	
	# Selecciona aleatoriamente un índice de pista disponible y elimina esa pista del arreglo.
	move $t4, $a0
	lw $a0, pistas_size
	jal numero_aleatorio
	move $a0, $v0
	
	jal eliminar_pista_indice
	move $t2, $v0
	
	# Llama a la subrutina correspondiente según el tipo de pista seleccionada.
    	li $t0, 1
    	beq $t2, $t0, llamar_mayor_menor

    	li $t0, 3
    	beq $t2, $t0, llamar_divisible

    	li $t0, 4
    	beq $t2, $t0, llamar_multiplo

    	li $t0, 5
    	beq $t2, $t0, llamar_suma_digitos

    	li $t0, 6
    	beq $t2, $t0, llamar_cifras

    	li $t0, 7
    	beq $t2, $t0, llamar_primo

    	li $t0, 8
    	beq $t2, $t0, llamar_ultimo_digito

    	li $t0, 9
    	beq $t2, $t0, llamar_cercania
	
    	j end_switch  # por si no coincide con ningún tipo

	# ===== FUNCIONES =====

	llamar_mayor_menor:
    		jal mostrarMayorMenor
    		j end_switch

	llamar_divisible:
    		jal mostrarDivisible
    		j end_switch

	llamar_multiplo:
    		jal mostrarMultiplo
    		j end_switch

	llamar_suma_digitos:
    		jal mostrarSumaDigitos
    		j end_switch

	llamar_cifras:
    		jal mostrarCantidadCifras
    		j end_switch

	llamar_primo:
    		jal mostrarPrimo
    		j end_switch

	llamar_ultimo_digito:
    		jal mostrarUltimoDigito
    		j end_switch

	llamar_cercania:
    		move $a0, $t4
    		jal mostrarCercaniaRango
    		j end_switch

	end_switch:
		lw $ra, 0($sp)
		lw $a0, 4($sp)
		add $sp, $sp, 8
		jr $ra
	


numero_aleatorio:
	move $t2, $a0
	#Obtener tiempo del sistema (en milisegundos)
	li $v0, 30
	syscall
	
	#Guardar semilla
	addi $t1, $a0, 1234
	
	mul $t1, $t1, 1664525 # Multiplicador estándar LCG
	addi $t1, $t1, 1013904 # Incremento estándar LCG
	
	# Máscara para obtener número positivo de 31 bits
	lui $t3, 0x7FFF      # carga parte alta (0x7FFF0000)lui $t3, 0x7FFF
	ori $t3, $t3, 0xFFFF # completa con parte baja (0x7FFFFFFF)
	and $t1, $t1, $t3 # $t0 = $t0 & 0x7FFFFFFF ? número positivo
	
	# Ajustar el valor para que quede dentro del rango solicitado
	div $t1, $t2
	mfhi $t2
	move $v0, $t2
	jr $ra
	
reiniciar_pistas: 
	# Inicializa o reinicia el arreglo de pistas disponibles y el número secreto a cero.
	add $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $s2, secreto
	li $s2, 0
	sw $s2, secreto
	la $s1, pistas_disponibles
	li $t2, 0
	addi $t4, $t2, 1
	for:
		bge $t2, 8, exit_reini
		bne $t4, 2, continuar2
		add $t4, $t4, 1
		j for
	continuar2:
		sll $t3, $t2, 2
		add $t3, $t3, $s1
		sw $t4, 0($t3)
		addi $t2,$t2,1
		addi $t4, $t4, 1
		j for
		
	exit_reini:
		li $t2, 8
		sw $t2, pistas_size
	
	lw $ra, 0($sp)
	add $sp, $sp, 4
	jr $ra
	

eliminar_pista_indice:
	# Elimina un elemento del arreglo pistas_disponibles en la posición indicada por $a0,
	# desplazando hacia la izquierda los elementos posteriores para llenar el espacio,
	# y actualiza el tamaño del arreglo pistas_size.
	# Devuelve el valor eliminado en $v0.
	add $sp, $sp, -8
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	la $s1, pistas_disponibles
	sll $t2, $a0, 2
	add $t2, $s1, $t2
	lw $t2, 0($t2)
	
	move $v0, $t2
	lw $t4, pistas_size
	addi $t4, $t4, -1
	for2:
		bge $a0, $t4, exit_eli
		addi $t3, $a0, 1
		sll $t5, $t3, 2
		add $t5, $t5, $s1
		lw $t5, 0($t5)
		sll $t2, $a0, 2
		add $t2, $s1, $t2
		sw $t5, 0($t2)
		addi $a0, $a0,1
		j for2
	
	exit_eli:
		sw $t4, pistas_size
		lw $ra, 0($sp)
		lw $a0, 4($sp)
		add $sp, $sp, 8
		jr $ra
		
#Comparación: dice si el número objetivo es mayor o menor que el ingresado.	
mostrarMayorMenor:
	add $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $t3, intento
	lw $s2, secreto
	li $v0, 4
	ble $s2, $t3, else1
	la $a0, msj_p1_2
	syscall
	move $a0, $t3
	li $v0, 1
	syscall
	li $v0, 4
	la $a0, nueva_linea
	syscall
	lw $ra, 0($sp)
	add $sp, $sp, 4
	jr $ra
		
	else1:
		la $a0, msj_p1_1
		syscall
		move $a0, $t3
		li $v0, 1
		syscall
		li $v0, 4
		la $a0, nueva_linea
		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
		jr $ra

#Paridad: indica si el número es par o impar.	
mostrarParImpar:
	add $sp, $sp, -4
	sw $ra, 0($sp)
	li $t2, 2
	div $s2, $t2
	mfhi $t2
	li $v0, 4
	bne $t2, $zero, else2
	la $a0, msj_p2_1
	syscall
	lw $ra, 0($sp)
	add $sp, $sp, 4
	jr $ra
	else2:
		la $a0, msj_p2_2
		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
		jr $ra


#Divisibilidad: señala si el número es divisible por valores comunes como 2, 3, 5, etc
mostrarDivisible:
	add $sp, $sp, -4
	sw $ra, 0($sp)
	li $a0, 4
	jal numero_aleatorio
	move $t2, $v0
	
	la $t3, divisible
	sll $t2, $t2, 2
	add $t2, $t2, $t3
	lw $t2, 0($t2)
	
	div $s2, $t2
	mfhi $t3
	li $v0, 4
	bne $t3, $zero, else3
	la $a0, msj_p3_1
	syscall
	li $v0, 1
	move $a0, $t2
	syscall
	li $v0, 4
	la $a0, nueva_linea
	syscall
	lw $ra, 0($sp)
	add $sp, $sp, 4
	jr $ra
	else3:
		la $a0, msj_p3_2
		syscall
		li $v0, 1
		move $a0, $t2
		syscall
		li $v0, 4
		la $a0, nueva_linea
		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
		jr $ra
		
#Múltiplo de valor: indica si el número es múltiplo de algún valor específico (por ejemplo, múltiplo de 4).
mostrarMultiplo:
	add $sp, $sp, -4
	sw $ra, 0($sp)
	li $a0, 4
	jal numero_aleatorio
	move $t2, $v0
	
	la $t3, divisible
	sll $t2, $t2, 2
	add $t2, $t2, $t3
	lw $t2, 0($t2)
	
	div $s2, $t2
	mfhi $t3
	li $v0, 4
	
	bne $t3, $zero, else4
	la $a0, msj_p4_1
	syscall
	li $v0, 1
	move $a0, $t2
	syscall
	li $v0, 4
	la $a0, nueva_linea
	syscall
	lw $ra, 0($sp)
	add $sp, $sp, 4
	jr $ra
	else4:
		la $a0, msj_p4_2
		syscall
		li $v0, 1
		move $a0, $t2
		syscall
		li $v0, 4
		la $a0, nueva_linea
		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
		jr $ra
	
#Suma de dígitos: entrega el resultado de sumar los dígitos del número.	
mostrarSumaDigitos:
	add $sp, $sp, -4
	sw $ra, 0($sp)
    	move $t2, $s2   
    	li $t3, 0          
	suma_loop:
    		beq $t2, $zero, suma_done

    		li $t4, 10
    		div $t2, $t4
    		mfhi $t5          
    		mflo $t2           

    		add $t3, $t3, $t5
    		j suma_loop

	suma_done:
    		la $a0, msj_p5_1
    		li $v0, 4
    		syscall

    		move $a0, $t3
    		li $v0, 1
    		syscall
    		li $v0, 4
    		la $a0, nueva_linea
    		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
    		jr $ra


#Cantidad de cifras: revela si el número tiene una, dos o más cifras.
mostrarCantidadCifras:
	add $sp, $sp, -4
	sw $ra, 0($sp)
    	lw $t2, secreto
   	li $t3, 0          

	cifras_loop:
    		addi $t3, $t3, 1
    		li $t4, 10
    		div $t2, $t4
    		mflo $t2
    		bgtz $t2, cifras_loop

    		la $a0, msj_p6_1
    		li $v0, 4
    		syscall

    		move $a0, $t3
    		li $v0, 1
    		syscall
    		li $v0, 4
		la $a0, nueva_linea
		syscall
		lw $ra, 0($sp)
		add $sp, $sp, 4
    		jr $ra

#Primalidad: informa si el número es primo o no. 
mostrarPrimo:
	add $sp, $sp, -4
	sw $ra, 0($sp)
    	move $t2, $s2
   	li $t3, 1
    	ble $t2, $t3, no_primo   # if n <= 1 ? no es primo

    	li $t4, 2                # i = 2

	primo_loop:
    		mul $t5, $t4, $t4        # i*i
    		bgt $t5, $t2, es_primo

    		div $t2, $t4
    		mfhi $t6
    		beq $t6, $zero, no_primo

    		addi $t4, $t4, 1
    		j primo_loop

	no_primo:
    		la $a0, msj_p7_1
    		li $v0, 4
    		syscall
    		la $a0, nueva_linea
    		syscall
    		lw $ra, 0($sp)
		add $sp, $sp, 4
    		jr $ra

	es_primo:
    		la $a0, msj_p7_2
    		li $v0, 4
    		syscall
    		la $a0, nueva_linea
    		lw $ra, 0($sp)
		add $sp, $sp, 4
    		jr $ra

#Terminación: especifica en qué dígito termina el número.	
mostrarUltimoDigito:
	add $sp, $sp, -4
	sw $ra, 0($sp)
   	move $t2, $s2
    	li $t3, 10
    	div $t2, $t3
    	mfhi $t4             # t4 = n % 10

    	la $a0, msj_p8_1
    	li $v0, 4
    	syscall

    	move $a0, $t4
    	li $v0, 1
    	syscall
    	li $v0, 4
    	la $a0, nueva_linea
    	syscall
	lw $ra, 0($sp)
	add $sp, $sp, 4
    	jr $ra
		

#Rango cercano: indica si el número se encuentra cerca de ciertos umbrales (por ejemplo, si está entre 20 y 30).	
mostrarCercaniaRango:
	add $sp, $sp, -8
	sw $ra, 0($sp)
	sw $a0, 4($sp)
    	li $t2, 0            # min = 0
    	sub $t4, $a0, $t2    # max - min
    	li $t5, 4
    	div $t4, $t5
    	mflo $t6             # cuarto = (max - min) / 4

    	add $t7, $t2, $t6    # min + cuarto
    	ble $s2, $t7, cerca_min

    	sub $t7, $a0, $t6    # max - cuarto
    	bge $s2, $t7, cerca_max

    	la $a0, msj_p9_3
    	li $v0, 4
    	syscall
    	j finalizar
	
	cerca_min:
    		la $a0, msj_p9_1
    		li $v0, 4
    		syscall
    		j finalizar

	cerca_max:
    		la $a0, msj_p9_2
    		li $v0, 4
    		syscall
    		j finalizar
	
	finalizar:
		li $v0, 4
		la $a0, nueva_linea
		syscall
		lw $ra, 0($sp)
		lw $a0, 4($sp)
		add $sp, $sp, 8
    		jr $ra
	
