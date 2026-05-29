
CLEAR
        lcBalancePoints = 218
        lcBalanceMoney = 7.5
        lcPointsEarned =  10
       lcTransactionDate = "2024-08-25T14:45:30Z"
       
       
        * Ofuscar el número de tarjeta
lcLoyaltyCard = "7027661000066442506"
lcCardDisplay = LEFT(lcLoyaltyCard, 4) + REPLICATE("*", LEN(lcLoyaltyCard) - 8) + RIGHT(lcLoyaltyCard, 4)

* Asumamos que tienes las demás variables definidas:
lcTxDate = getFechaTime(lcTransactionDate)  && Ejemplo de fecha
lcPointsEarned = 100  && Ejemplo de puntos ganados
lcBalancePoints = 4530  && Ejemplo de saldo de puntos

* Generar el texto para imprimir
lcMessage = "Número de tarjeta o identificador Bonus (" + lcCardDisplay + ")" + CHR(13) + ;
            "Gano " + STR(lcPointsEarned) + " puntos Bonus. Su" + CHR(13) + ;
            "nuevo saldo al " + lcTxDate + " es " + STR(lcBalancePoints)

* Imprimir el mensaje
WAIT WINDOW lcMessage
