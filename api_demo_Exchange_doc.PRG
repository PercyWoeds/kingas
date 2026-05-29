LOCAL mensaje, lcTaxIdentifier 
clear
SET ECHO OFF 
SET DELETED ON 

SET EXCLUSIVE OFF 
SET PROCEDURE TO libreriaapi
lcTaxIdentifier = ""
mensaje = ""

DO FORM document_token.SCX TO lcTokenIdentifier

WAIT WINDOW lcTokenIdentifier


IF EMPTY(lcTokenIdentifier)
	
	RETURN .f.

ENDIF 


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


lcIdentifier_number = cDni
* Asume que lnTotalAmount es un valor numérico, por ejemplo:
lnTotalAmount = 1
* Obtener la fecha y hora actual

lcDateTimeFormatted = getFechaActual()

IF EMPTY(lcIdentifier_number ) 
  MESSAGEBOX( "Debe ingresar un documento de identidad valido ",48,"Bonus")
		
RETURN 
ENDIF 
* Asignar los valores al JSON
loJson.UpdateString("commerceCode", lcCommerceCode )
loJson.UpdateString("identifier", lcIdentifier_number )
loJson.UpdateInt("identifierType",lnIdentifierType  )
loJson.UpdateString("transactionDate", lcDateTimeFormatted )
loJson.UpdateString("posId", "000001")
loJson.UpdateString("posSequential", STR(mo01i.sale_id,6))

loJson.UpdateNumber("totalAmount", lnTotalAmount )

loJson.UpdateString("userName", "KINGAS")
loJson.UpdateString("transactionCode","OT" + STR(mo01i.sale_id,6))
loJson.UpdateString("taxIdentifier", lcTaxIdentifier)
loJson.UpdateString("token", lcTokenIdentifier)


* Crear el array de transactionDetails
loProduct = CreateObject('Chilkat_9_5_0.JsonObject')

 

SELECT mo01i
GO TOP 
lnIndex = 0
DO WHILE !EOF()

     && Para empezar desde 0 como índice en JSON
 
   
    * Agregar rol

    
    loProduct.UpdateString("exchangeDetailProducts[" + ALLTRIM(STR(lnIndex)) + "].productCode",  mo01i.product_Code)
      
    * Agregar viewable_for_sharing
    loProduct.UpdateNumber("exchangeDetailProducts[" + ALLTRIM(STR(lnIndex)) + "].productQuantity", mo01i.cantidad)
    
    * Agregar eula_create_date
    loProduct.UpdateNumber("exchangeDetailProducts[" + ALLTRIM(STR(lnIndex)) + "].productTotalAmount",  mo01i.importe)

    loProduct.UpdateString("exchangeDetailProducts[" + ALLTRIM(STR(lnIndex)) + "].productDescription", mo01i.nom_prod)
	
	
	lnIndex = lnIndex + 1 
	
	SELECT mo01i 

IF !EOF()
	SKIP 
ELSE
	EXIT 
ENDIF 

ENDDO 
 ?loProduct.Emit()


loJson.AddArrayAt(-1,"exchangeDetailProducts")
loJsonUsersDest = loJson.ArrayOf("exchangeDetailProducts")
loJsonUsersSrc = loProduct.ArrayOf("exchangeDetailProducts")
* Copy the array items from source to dest
loJsonUsersDest.AppendArrayItems(loJsonUsersSrc)


RELEASE loJsonUsersDest
RELEASE loJsonUsersSrc


* Obtener el JSON como string
LOCAL lcJsonString
lcJsonString = loJson.Emit()



* Mostrar el JSON para verificar
? "json"
?lcJsonString



LOCAL loHttp, loResp
loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")


* Configurar la solicitud
loHttp.Open("POST", "https://connections-uat.primax.com/loyalty/api/v2/Exchange/Document", .F.)
 * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "811e87dcccc04b869b9945c6a5477a96")
    loHttp.SetRequestHeader("X-loyalty-program-id", "1")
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
        MESSAGEBOX( "Acumulacion de Puntos ejecutado con exito",48,"Bonus")
		
	
		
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
            DO CASE
                CASE loHttp.Status = 400
                  
                    mensaje =  "Error 400: Bad Request"
                    
                CASE loHttp.Status = 401
               
                    mensaje = "Error 401: Unauthorized. Access token is missing or invalid."
                CASE loHttp.Status = 404
                  
               
                     mensaje = "Error 404: Not Found"
                CASE loHttp.Status = 502
                 
                    
                    mensaje = "Error 502: Bad Gateway"
                    
                    
                OTHERWISE
                
                
                
                
			                * Examine the values:
			                
			    MESSAGEBOX("Error " + TRANSFORM(loHttp.Status),16, "Error")
				i = 0
				lnNumPets2 = loResponseJson.SizeOfArray("messages")
				
				DO WHILE i < lnNumPets2
				    loResponseJson.I = i
				  
				       
				     lcAllDescriptions = lcAllDescriptions + STR(i) + ": " + loResponseJson.StringOf("messages[i].description") + CHR(13) + CHR(10)
		
		
				    i = i + 1
				ENDDO


                 
                    
            ENDCASE
             MESSAGEBOX(mensaje + lcAllDescriptions  )
            
            
            
            SELECT mo01i 
            GO TOP 
            REPLACE status WITH STR(loHttp.Status,10)
            REPLACE message WITH mensaje 
            
            
            
        ENDIF
*!*	    
*!*	    CATCH TO loErr
*!*	        * Manejo de excepciones en caso de fallo
*!*	        MESSAGEBOX("Error **: " + loErr.Message)
*!*	        
*!*	    ENDTRY
*!*	    