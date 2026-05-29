	LOCAL mensaje
SET ECHO OFF 
SET DELETED ON 

SET EXCLUSIVE OFF 
SET PROCEDURE TO libreriaapi
CLEAR 
SELECT mo01i
GO top

STORE serie TO lcSerie
STORE numero TO lcNumero 

STORE ALLTRIM(serie)+ALLTRIM(lcNumero) TO lcTaxIdentifier 

* Inicializa el objeto JsonObject
LOCAL loJson, loTransactionDetails, loProduct

lnTxFidelizada = 0

lcAllDescriptions = "" 
mensaje = ""

loJson = CreateObject('Chilkat_9_5_0.JsonObject')


* Asume que lnTotalAmount es un valor numérico, por ejemplo:
lnTotalAmount = 100.00 
* Obtener la fecha y hora actual

lcDateTimeFormatted = getFechaActual()

IF EMPTY(lcIdentifier ) 
  MESSAGEBOX( "Debe ingresar un documento de identidad valido ",48,"Bonus")
		
RETURN 
ENDIF 
* Asignar los valores al JSON

* Añadir los campos principales
loJson.UpdateInt("clientInfo.documentType", lnIdentifierType )
loJson.UpdateString("clientInfo.documentNumber", lcIdentifier)

loJson.UpdateString("commerceCode", lcCommerceCode )

loJson.UpdateString("posId", "000001")
loJson.UpdateString("posSequential", STR(mo01i.sale_id,6))

loJson.UpdateNumber("totalAmount", lnTotalAmount )

loJson.UpdateString("transactionDate", lcDateTimeFormatted )

loJson.UpdateString("userName", "KINGAS")

loJson.UpdateString("transactionCode","OT" + STR(mo01i.sale_id,6))
loJson.UpdateString("taxIdentifier", lcTaxIdentifier)
* Crear el Details de la transaction
?lnTxFidelizada 
IF lnTxFidelizada = 1
loJson.UpdateBool("isTxLoyalty", .T.)
loJson.UpdateString("loyaltyCustomerId",lcLoyaltyCard )
ELSE 
loJson.UpdateBool("isTxLoyalty", .f.)
loJson.UpdateNull("loyaltyCustomerId")

ENDIF 
loJson.UpdateString("licensePlate", "ABC123")
loJson.UpdateInt("clientType", 1)
loJson.UpdateNull("clientIdentifierCode")
loJson.UpdateBool("promotionCouponIsPhysical", .F.)

LOCAL lcLoyaltyAmount, lcCashAmount,lcTarjetaPago


* Mostrar el JSON para verificar
loJson.EmitCompact = 0


* Crear el array de transactionDetails
loProduct = CreateObject('Chilkat_9_5_0.JsonObject')

 

SELECT mo01i
GO TOP 
lnIndex = 0
DO WHILE !EOF()

     && Para empezar desde 0 como índice en JSON
 
   
    * Agregar rol

    
    loProduct.UpdateString("transactionDetail[" + ALLTRIM(STR(lnIndex)) + "].productCode",  mo01i.product_Code)
      
    * Agregar viewable_for_sharing
    loProduct.UpdateNumber("transactionDetail[" + ALLTRIM(STR(lnIndex)) + "].productQuantity", mo01i.cantidad)
    
    * Agregar eula_create_date
    loProduct.UpdateNumber("transactionDetail[" + ALLTRIM(STR(lnIndex)) + "].productTotalAmount",  mo01i.importe)

    loProduct.UpdateString("transactionDetail[" + ALLTRIM(STR(lnIndex)) + "].productDescription", mo01i.nom_prod)
	
	
	lnIndex = lnIndex + 1 
	
	SELECT mo01i 

IF !EOF()
	SKIP 
ELSE
	EXIT 
ENDIF 

ENDDO 
 

loJson.AddArrayAt(-1,"transactionDetail")
loJsonUsersDest = loJson.ArrayOf("transactionDetail")
loJsonUsersSrc = loProduct.ArrayOf("transactionDetail")
* Copy the array items from source to dest
loJsonUsersDest.AppendArrayItems(loJsonUsersSrc)



RELEASE loJsonUsersDest
RELEASE loJsonUsersSrc


* Construir dinámicamente el array de paymentMethods
lnIndex = 0
lcLoyaltyAmount = 0
lcCashAmount = 100.00 
lcTarjetaPago = 0  


* Agregar método de pago - Tarjeta de crédito
IF lcTarjetaPago  > 0 && El usuario ingresó detalles de la tarjeta
    loJson.UpdateInt("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].paymentMethodType", 1)
    loJson.UpdateString("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].cardBrand", lccardBrand )
    loJson.UpdateString("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].cardBank", lccardBank)
    loJson.UpdateInt("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].cardBIN", 0)
    loJson.UpdateNumber("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].amount",lcTarjetaPago  )
    lnIndex = lnIndex + 1
ENDIF

* Agregar método de pago - Programa de lealtad
IF lcLoyaltyAmount > 0 && El usuario ingresó detalles del programa de lealtad
    loJson.UpdateInt("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].paymentMethodType", 7 )
    loJson.UpdateNumber("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].amount", lcLoyaltyAmount  )
    lnIndex = lnIndex + 1
ENDIF

* Agregar método de pago - Efectivo
IF lcCashAmount > 0 && El usuario ingresó detalles en efectivo
    loJson.UpdateInt("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].paymentMethodType", 0 ) && Ejemplo tipo 3 para efectivo
    loJson.UpdateNumber("paymentMethods[" + ALLTRIM(STR(lnIndex)) + "].amount", lcCashAmount  )
    lnIndex = lnIndex + 1
ENDIF


* Obtener el JSON como string
LOCAL lcJsonString
lcJsonString = loJson.Emit()



* Mostrar el JSON para verificar

?lcJsonString



LOCAL loHttp, loResp
loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")


* Configurar la solicitud
loHttp.Open("POST", "https://connections-uat.primax.com/transactions/api/v2/Transaction", .F.)

 * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "811e87dcccc04b869b9945c6a5477a96")
    loHttp.SetRequestHeader("X-country-Id", "1")
    loHttp.SetRequestHeader("Authorization", "Bearer " + access_token)
    loHttp.SetRequestHeader("Content-Type", "application/json")
    

* Enviar la solicitud POST con el cuerpo JSON
loHttp.Send(lcJsonString)

* Obtener la respuesta
lcResponse = loHttp.ResponseText


*!*	* Imprimir el código de estado y el cuerpo de la respuesta
*!*	? "Response Code: " + STR(loHttp.Status)
*!*	? "Response Body: " + lcResponse

* Decodificar la respuesta JSON si es necesario
loResponseJson = CreateObject('Chilkat_9_5_0.JsonObject')


* Intentar cargar el JSON y manejar posibles errores
IF loResponseJson.Load(lcResponse) = 0
    MESSAGEBOX("Error al cargar JSON: " + loResponseJson.LastErrorText ,48, "Error")
    
    RETURN
ENDIF

* Obtener el estado de la respuesta
lcStatusCode = loResponseJson.StringOf("status")



 * Verificar si hubo un error HTTP
        IF loHttp.Status = 200
					  
		
		 * Procesar respuesta exitosa
*!*	        ? "Success Response"
*!*	        
*!*	        * Obtener y mostrar datos
*!*	        ?loResponseJson.StringOf("data.balanceMoney")
        
        lcTransactionDate = loResponseJson.StringOf("data.transactionDate")
        lcBalancePoints = loResponseJson.IntOf("data.balancePoints")
        lcBalanceMoney = loResponseJson.IntOf("data.balanceMoney")
        lcPointsEarned = loResponseJson.IntOf("data.pointsEarned")
        lcLoyaltyCard  =  loResponseJson.IntOf("data.loyaltyCard")
        
        
        
*!*	        ? "Transaction Date: " + lcTransactionDate
*!*	        ? "Balance Points: " + STR(lcBalancePoints)
*!*	        ? "Balance Money: " + lcBalanceMoney
        MESSAGEBOX( "Transacion registrada con exito",48,"Bonus")
		
	
		
		* Inicializa la variable para almacenar las descripciones
	

		i = 0
		lnNumPets = loResponseJson.SizeOfArray("messages")

		DO WHILE i < lnNumPets
		    loResponseJson.I = i
		    * Concatenar cada descripción al acumulador con un salto de línea
		    lcAllDescriptions = lcAllDescriptions + STR(i) + ": " + loResponseJson.StringOf("messages[i].description") + CHR(13) + CHR(10)
		    i = i + 1
		ENDDO


		
		
		
		  SELECT mo01i 
            GO TOP 
            REPLACE status WITH STR(loHttp.Status,10)
            REPLACE message WITH "Success Response"


		
         
        ELSE
            * Manejar diferentes códigos de error HTTP
           
                
                
                
			                * Examine the values:
			                
			    MESSAGEBOX("Error " + TRANSFORM(loHttp.Status),16, "Error")
				i = 0
				lnNumPets2 = loResponseJson.SizeOfArray("messages")
				
				DO WHILE i < lnNumPets2
				    loResponseJson.I = i
				  
				       
				     lcAllDescriptions = lcAllDescriptions + STR(i) + ": " + loResponseJson.StringOf("messages[i].description") + CHR(13) + CHR(10)
		
		
				    i = i + 1
				ENDDO


                 
             MESSAGEBOX(mensaje + lcAllDescriptions  )
            
            
            
            SELECT mo01i 
            GO TOP 
            REPLACE status WITH STR(loHttp.Status,10)
            REPLACE message WITH lcAllDescriptions  
            
            
            
        ENDIF
*!*	    
*!*	    CATCH TO loErr
*!*	        * Manejo de excepciones en caso de fallo
*!*	        MESSAGEBOX("Error **: " + loErr.Message)
*!*	        
*!*	    ENDTRY
*!*	    