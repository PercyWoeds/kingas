
CLEAR
CLOSE DATABASES all

SET EXCLUSIVE OFF 
SET PROCEDURE TO libreriaapi

SELECT 0
USE mo01i 


* Inicializa el objeto JsonObject
LOCAL loJson, loTransactionDetails, loProduct
loJson = CreateObject('Chilkat_9_5_0.JsonObject')
lcComercialCode = "010307"
lcIdentifierType =  1
lcIdentifier_number = "10383450"
* Asume que lnTotalAmount es un valor numérico, por ejemplo:
lnTotalAmount = 1500.00	
* Obtener la fecha y hora actual

lcDateTimeFormatted = getFechaActual()

* Asignar los valores al JSON
loJson.UpdateString("commerceCode", lcComercialCode)
loJson.UpdateString("identifier", lcIdentifier_number )
loJson.UpdateInt("identifierType",lcIdentifierType  )
loJson.UpdateString("transactionDate", lcDateTimeFormatted )
loJson.UpdateString("posId", "TA0005")
loJson.UpdateString("posSequential", "294996")

loJson.UpdateNumber("totalAmount", lnTotalAmount )

loJson.UpdateString("userName", "KINGAS")
loJson.UpdateString("transactionCode", "OT1002020")
loJson.UpdateString("taxIdentifier", "BA01002020")

* Crear el array de transactionDetails
loProduct = CreateObject('Chilkat_9_5_0.JsonObject')

SELECT mo01i
GO top
  lnIndex = 0  && Para empezar desde 0 como índice en JSON
 
   
    


DO WHILE !EOF()

 
   
    * Agregar rol

    
    loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productCode",  mo01i.product_Code)
      
    * Agregar viewable_for_sharing
    loProduct.UpdateNumber("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productQuantity", mo01i.cantidad)
    
    * Agregar eula_create_date
    loProduct.UpdateNumber("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productTotalAmount",  mo01i.importe)

    loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productDescription", mo01i.nom_prod)
	lnIndex = lnIndex  + 1

IF !EOF()
	SKIP 
ELSE
	EXIT 
ENDIF 

ENDDO 
? loProduct.Emit()
*? loProduct
loJson.AddArrayAt(-1,"transactionDetails")

loJsonUsersDest = loJson.ArrayOf("transactionDetails")
loJsonUsersSrc = loProduct.ArrayOf("transactionDetails")
* Copy the array items from source to dest
loJsonUsersDest.AppendArrayItems(loJsonUsersSrc)
RELEASE loJsonUsersDest
RELEASE loJsonUsersSrc


* Obtener el JSON como string
LOCAL lcJsonString
lcJsonString = loJson.Emit()

* Mostrar el JSON para verificar

?lcJsonString



LOCAL loHttp, loResp
loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")


* Configurar la solicitud
loHttp.Open("POST", "https://connections-uat.primax.com/loyalty/api/v2/Accumulate", .F.)

 * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "811e87dcccc04b869b9945c6a5477a96")
    loHttp.SetRequestHeader("X-loyalty-program-id", "1")
    loHttp.SetRequestHeader("Authorization", "Bearer " + access_token)
    loHttp.SetRequestHeader("Content-Type", "application/json")
    

* Enviar la solicitud POST con el cuerpo JSON
loHttp.Send(lcJsonString)

* Obtener la respuesta
lcResponse = loHttp.ResponseText

* Imprimir el código de estado y el cuerpo de la respuesta
? "Response Code: " + STR(loHttp.Status)
? "Response Body: " + lcResponse

* Decodificar la respuesta JSON si es necesario
loResponseJson = CreateObject('Chilkat_9_5_0.JsonObject')


* Intentar cargar el JSON y manejar posibles errores
IF loResponseJson.Load(lcResponse) = 0
    ? "Error al cargar JSON: " + loResponseJson.LastErrorText
    RETURN
ENDIF

* Obtener el estado de la respuesta
lcStatusCode = loResponseJson.StringOf("status")
?lcStatusCode 


 * Verificar si hubo un error HTTP
        IF loHttp.Status = 200
					  
		
		 * Procesar respuesta exitosa
        ? "Success Response"
        
        * Obtener y mostrar datos
        ?loResponseJson.StringOf("data.balanceMoney")
        
        lcTransactionDate = loResponseJson.StringOf("data.transactionDate")
        lcBalancePoints = loResponseJson.IntOf("data.balancePoints")
        lcBalanceMoney = loResponseJson.StringOf("data.balanceMoney")
        
        ? "Transaction Date: " + lcTransactionDate
        ? "Balance Points: " + STR(lcBalancePoints)
        ? "Balance Money: " + lcBalanceMoney
        MESSAGEBOX( "Bonus Paga ejecutado con exito",48,"Bonus Paga")
		
		* Examine the values:
		i = 0
		lnNumPets = loResponseJson.SizeOfArray("messages")
		DO WHILE i < lnNumPets
		    loResponseJson.I = i
		    ? STR(i) + ": " + loResponseJson.StringOf("messages[i].description")
		    i = i + 1
		ENDDO


		
         
        ELSE
            * Manejar diferentes códigos de error HTTP
            DO CASE
                CASE loHttp.Status = 400
                    MESSAGEBOX("Error 400: Bad Request")
                CASE loHttp.Status = 401
                    MESSAGEBOX("Error 401: Unauthorized. Access token is missing or invalid.")
                CASE loHttp.Status = 404
                    MESSAGEBOX("Error 404: Not Found")
               
                    
                CASE loHttp.Status = 502
                    MESSAGEBOX("Error 502: Bad Gateway")
                OTHERWISE
                
			                * Examine the values:
				i = 0
				lnNumPets = loResponseJson.SizeOfArray("messages")
				DO WHILE i < lnNumPets
				    loResponseJson.I = i
				     mensaje = loResponseJson.StringOf("messages[i].description")
				       MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + ": " + mensaje )
				    i = i + 1
				ENDDO


                 
                    
            ENDCASE
        ENDIF
*!*	    
*!*	    CATCH TO loErr
*!*	        * Manejo de excepciones en caso de fallo
*!*	        MESSAGEBOX("Error **: " + loErr.Message)
*!*	        
*!*	    ENDTRY
*!*	    
ENDFUNC

