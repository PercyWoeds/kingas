clear
set decimal to 10
SET PROCEDURE TO json.prg ADDITIVE


FUNCTION GetJsonValue(lcJson, lcKey)    
LOCAL lcStart, lcEnd, lcValue    
lcStart = ATC('"' + lcKey + '":', lcJson) + LEN(lcKey) + 3    
lcEnd = ATC('"', lcJson, lcStart + 1)    
lcValue = SUBSTR(lcJson, lcStart, lcEnd - lcStart)    
RETURN lcValue
ENDFUNC

*!*	FUNCTION GetAccessToken   
*!*	 LOCAL loHttp, lcUrl, lcClientId, lcClientSecret, lcSubscriptionKey, lcResponse, lcToken   
*!*	  * Inicializar objetos y variables 
*!*	     loHttp = CREATEOBJECT("WinHttp.WinHttpRequest.5.1")    
*!*	       lcUrl = "https://connections.primax.com/access-token/"  && Reemplazar con tu endpoint real   
*!*	     lcClientId = ""  && Reemplazar con tu client_id real  
*!*	       lcClientSecret = "" && Reemplazar con tu client_secret real    
*!*	       lcSubscriptionKey = ""  && Reemplazar con tu Subscription Key    
*!*	 * Configurar la solicitud HTTP POST   
*!*	 
*!*	 
*!*	 * Configurar la solicitud HTTP POST   
*!*	 * Configurar la solicitud HTTP POST   
*!*		   loHttp.Open("POST", lcUrl, .F.)   
*!*		   loHttp.SetRequestHeader("Content-Type", "application/x-www-form-urlencoded") 
*!*		   loHttp.SetRequestHeader("client_id", lcClientId)   
*!*		   loHttp.SetRequestHeader("client_secret", lcClientSecret)  
*!*		   loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", lcSubscriptionKey)   
*!*		  * Enviar la solicitud  
*!*		    loHttp.Send()
*!*	  * Recibir la respuesta
*!*	    lcResponse = loHttp.ResponseText

*!*	    * Decodificar el JSON de la respuesta
*!*	    loResponse = JSON_DECODE0(lcResponse)

*!*	    * Validar si se obtuvo el token correctamente
*!*	    IF TYPE("loResponse.error") = "C"
*!*	        * Hubo un error en la obtenci�n del token
*!*	*!*	        ? "Error al obtener el token:"
*!*	*!*	        ? "Descripci�n del error: " + loResponse.error_description
*!*	*!*	        ? "C�digo del error: " + TRANSFORM(loResponse.error_codes[1])

*!*	*	 MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + loResponse.error_description,16, "Error")
*!*	                  

*!*	        RETURN .F.
*!*	    ELSE
*!*	        * Token obtenido correctamente
*!*	 	 *      	        ? "Acceso obtenido"
*!*	        
*!*	        RETURN loResponse.access_token
*!*	    ENDIF
*!*	ENDFUNC
*!*	    
*!*	    
FUNCTION GetAccessToken
    LOCAL loHttp, lcUrl, lcClientId, lcClientSecret, lcSubscriptionKey, lcResponse, loResponse
    LOCAL lcTokenFile, lcToken, lnLastTime, lnNow

    * Archivo donde guardar�s temporalmente el token y su hora
    lcTokenFile = "access_token.txt"

    * Si el archivo existe, lee el token y su hora
    IF FILE(lcTokenFile)
        lcToken = FILETOSTR(lcTokenFile)
        lnLastTime = VAL(GETWORDNUM(lcToken, 2, "|"))   && Tiempo almacenado en segundos
        lcToken = GETWORDNUM(lcToken, 1, "|")           && El token real
        lnNow = SECONDS(DATETIME())

        * Si no ha pasado una hora (3600 segundos), devuelve el token guardado
        IF (lnNow - lnLastTime) < 3600
            RETURN lcToken
        ENDIF
    ENDIF

    * --- Caso contrario, se debe renovar el token ---
    loHttp = CREATEOBJECT("WinHttp.WinHttpRequest.5.1")
    lcUrl = "https://connections.primax.com/access-token/"
    lcClientId = ""
    lcClientSecret =""
    lcSubscriptionKey = ""

    loHttp.Open("POST", lcUrl, .F.)
    loHttp.SetRequestHeader("Content-Type", "application/x-www-form-urlencoded")
    loHttp.SetRequestHeader("client_id", lcClientId)
    loHttp.SetRequestHeader("client_secret", lcClientSecret)
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", lcSubscriptionKey)
    loHttp.Send()

    lcResponse = loHttp.ResponseText
    loResponse = JSON_DECODE0(lcResponse)

    IF TYPE("loResponse.error") = "C"
        * Error al obtener token
        MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + loResponse.error_description,16, "Error")
        RETURN .F.
    ELSE
        * Token obtenido correctamente
        lcToken = loResponse.access_token

        * Guardar token y hora actual (en segundos desde medianoche)
        STRTOFILE(lcToken + "|" + TRANSFORM(SECONDS(DATETIME())), lcTokenFile, 0)

        RETURN lcToken
    ENDIF
ENDFUNC


FUNCTION CallProtectedApi   
 LOCAL lcToken, loHttp, lcUrl, lcResponse   
  * Obtener el token de acceso   
   lcToken = GetAccessToken()   
    * Configurar y realizar la solicitud a la API protegida  
      loHttp = CREATEOBJECT("WinHttp.WinHttpRequest.5.1")   
       lcUrl = "https://tu-api-endpoint.com/protected-resource"  
       && Reemplazar con tu endpoint real  
         loHttp.Open("GET", lcUrl, .F.)   
          loHttp.SetRequestHeader("Authorization", "Bearer " + lcToken)   
           loHttp.Send()   
            * Obtener la respuesta  
              lcResponse = loHttp.ResponseText 
                 RETURN lcResponse
 ENDFUNC


FUNCTION JSON_DECODE0(lcJson) 
   LOCAL loJsonObject, loScript    
   * Crear un objeto vacio  
 loJsonObject = CREATEOBJECT("Empty")  
   * Utilizar el motor de scripting de Windows para evaluar el JSON
   loScript = CREATEOBJECT("ScriptControl")  
 loScript.Language = "JScript"  
   * Evaluar el JSON para convertirlo en un objeto VFP    
   loScript.Eval("var result = " + lcJson + ";") 
  loJsonObject = loScript.Eval("result")   
   RETURN loJsonObject
   ENDFUNC
  
  
  
  **************************************************
  
  ***BALANCE
  **************************************************
     
* Funci�n para obtener el balance
FUNCTION GetBalance1
  PARAMETERS lcTransactionDate, lcCommerceCode, lcPosId, lcIdentifier, lnIdentifierType,lcUserName 

   lnTxFidelizada = 0
   lcAcumulaPuntos = .t.
   lcCanje         = .t.
   
    LOCAL lcToken, loHttp, lcUrl, lcResponseText

    * Llamar a la funci�n para obtener el Access Token
    lcToken = access_token
    
    IF EMPTY(lcToken)
        MessageBox("No se pudo obtener el Access Token.")
        RETURN

    ENDIF
		
		WAIT WINDOW "COMUNICANDOSE CON BONUS..." NOWAIT 

    * Crear un objeto HTTP
    loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")

TRY 
    * Configurar la URL con los par�metros de la solicitud

            lcUrl = "https://connections.primax.com/loyalty/api/v2/Balance"
    lcUrl = lcUrl + "?TransactionDate=" + lcTransactionDate
    lcUrl = lcUrl + "&CommerceCode=" + lcCommerceCode
    lcUrl = lcUrl + "&PosId=" + lcPosId
    lcUrl = lcUrl + "&Identifier=" + lcIdentifier
    lcUrl = lcUrl + "&IdentifierType=" + TRANSFORM(lnIdentifierType)
    
     IF !EMPTY(lcUserName)
        lcUrl = lcUrl + "&UserName=" + lcUserName
    ENDIF

    * Abrir la solicitud HTTP GET
    loHttp.Open("GET", lcUrl, .F.)

    * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "5d51a7ef5264416bbe167d4496153660")
    loHttp.SetRequestHeader("X-loyalty-program-id", "1")
    loHttp.SetRequestHeader("Authorization", "Bearer " + lcToken)

    * Enviar la solicitud
    * Enviar la solicitud
        loHttp.Send()

        * Obtener la respuesta
        lcResponse = loHttp.ResponseText
		

	* Parsear la respuesta JSON
    *    loResponse = json_DECODE(lcResponse)
			* A JSON object must be loaded using JsonObject
		loJsonObject = CreateObject('Chilkat_9_5_0.JsonObject')
		loJsonObject.Load(lcResponse )

	
        * Verificar si hubo un error HTTP
        IF loHttp.Status = 200
					  
		
		LcFullName = loJsonObject.StringOf("data.fullName")
		LcBalancePoints = loJsonObject.IntOf("data.balancePoints")
		LcBalanceMoney = loJsonObject.IntOf("data.balanceMoney")
		lcLoyaltyCard = loJsonObject.StringOf("data.loyaltyCard")
		
		
		&&transacion fidelizada 
		
		lnTxFidelizada = 1
		
		* Examine the values:
		i = 0
		lnNumPets = loJsonObject.SizeOfArray("messages")
		DO WHILE i < lnNumPets
		    loJsonObject.I = i
		   
		      MESSAGEBOX( TRANSFORM(loHttp.Status) + STR(i) + ": " + loJsonObject.StringOf("messages[i].description") )
		    i = i + 1
		ENDDO


		
         
        ELSE
            * Manejar diferentes c�digos de error HTTP
            WAIT WINDOW TRANSFORM(loHttp.Status) 
            
           
            
		LcFullName = ""
		LcBalancePoints = 0 
		LcBalanceMoney = 0
		lcLoyaltyCard = ""
		
		
           
                * Examine the values:
            lnTxFidelizada = 0
		i = 0
		lcErrorcode= ""
		lnNumPets = loJsonObject.SizeOfArray("messages")
		DO WHILE i < lnNumPets
		    loJsonObject.I = i
		      lcErrorcode= loJsonObject.StringOf("messages[i].code")
		     
		     mensaje = loJsonObject.StringOf("messages[i].description")
		     
		       MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + ": " + lcErrorCode + " >>  " + mensaje )
		       
			       IF lcErrorcode== "002.002.044"
			       			 lnTxFidelizada = 0
				   ENDIF 			       
				    IF lcErrorcode== "001.002.075"
			       			 lnTxFidelizada = 1
				   ENDIF 
				   IF lcErrorcode== "001.002.908"
				    		 lcAcumulaPuntos = .f.
			       			 lcCanje = .f.
							 lnTxFidelizada = 0
				       			 
			       ENDIF 
			       
				   IF lcErrorcode== "001.003.901"
			       			 lcAcumulaPuntos = .f.
			       			 lnTxFidelizada = 0

			       ENDIF 
				   IF lcErrorcode== "001.003.902"
						 lnTxFidelizada = 0
			       		 lcCanje = .f.
			       ENDIF 
				   
			    
		    i = i + 1
		ENDDO
	
			     LcFullName = "CLIENTE NO FIDELIZADO" 
           
            
            IF RIGHT(lcErrorcode,3) == "504" OR  RIGHT(lcErrorcode,3) == "500"
           		 lcMessage   = "Sus puntos bonus seran abonados en las proximas 24 horas "
            ELSE 
           		 lcMessage = ""
            ENDIF 
                                  
          
        ENDIF
        
        

    
    CATCH TO loErr
        * Manejo de excepciones en caso de fallo
        MESSAGEBOX("Error: " + loErr.Message)
    ENDTRY
ENDFUNC



FUNCTION GetBalance
    PARAMETERS lcTransactionDate, lcCommerceCode, lcPosId, lcIdentifier, lnIdentifierType, lcUserName 

    lnTxFidelizada = 0
    lcAcumulaPuntos = .t.
    lcCanje         = .t.
    
    LOCAL lcToken, loHttp, lcUrl, lcResponseText

    * Llamar a la funci�n para obtener el Access Token
    lcToken = access_token
    
    IF EMPTY(lcToken)
        MessageBox("No se pudo obtener el Access Token.")
        RETURN
    ENDIF
		
    WAIT WINDOW "COMUNICANDOSE CON BONUS..." NOWAIT 

    * Crear un objeto HTTP
    loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")

    TRY 
        * Configurar la URL con los par�metros de la solicitud
        lcUrl = "https://connections.primax.com/loyalty/api/v2/Balance"
        lcUrl = lcUrl + "?TransactionDate=" + lcTransactionDate
        lcUrl = lcUrl + "&CommerceCode=" + lcCommerceCode
        lcUrl = lcUrl + "&PosId=" + lcPosId
        lcUrl = lcUrl + "&Identifier=" + lcIdentifier
        lcUrl = lcUrl + "&IdentifierType=" + TRANSFORM(lnIdentifierType)
    
        IF !EMPTY(lcUserName)
            lcUrl = lcUrl + "&UserName=" + lcUserName
        ENDIF

        * Abrir la solicitud HTTP GET
    loHttp.Open("GET", lcUrl, .F.)

    * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "5d51a7ef5264416bbe167d4496153660")
    loHttp.SetRequestHeader("X-loyalty-program-id", "1")
    loHttp.SetRequestHeader("Authorization", "Bearer " + lcToken)

    * Enviar la solicitud
    * Enviar la solicitud
        loHttp.Send()

        * Obtener la respuesta
        lcResponse = loHttp.ResponseText
		
		
        * Parsear la respuesta JSON
        loJsonObject = CreateObject('Chilkat_9_5_0.JsonObject')
        loJsonObject.Load(lcResponse)

        * Verificar el estado HTTP
        
        WAIT WINDOW TRANSFORM(loHttp.Status)
        
        
        IF loHttp.Status = 200
            * Procesar la respuesta exitosa
            LcFullName = loJsonObject.StringOf("data.fullName")
            LcBalancePoints = loJsonObject.IntOf("data.balancePoints")
            LcBalanceMoney = loJsonObject.IntOf("data.balanceMoney")
            lcLoyaltyCard = loJsonObject.StringOf("data.loyaltyCard")
			
            lnTxFidelizada = 1

            * Procesar mensajes si existen
            i = 0
            lnNumMessages = loJsonObject.SizeOfArray("messages")
            DO WHILE i < lnNumMessages
                loJsonObject.I = i
                MESSAGEBOX(TRANSFORM(loHttp.Status) + STR(i) + ": " + loJsonObject.StringOf("messages[i].description"))
                i = i + 1
            ENDDO
		
        ELSE
            * Manejar diferentes c�digos de error HTTP
          
            * Inicializar valores predeterminados en caso de error
             LcFullName = "CLIENTE NO FIDELIZADO" 
            LcBalancePoints = 0 
            LcBalanceMoney = 0
            lcLoyaltyCard = ""
            lnTxFidelizada = 0
            
            * Procesar seg�n c�digos de error espec�ficos
            DO CASE
                 CASE loHttp.Status = 400 OR loHttp.Status = 404 
                
                    lcAcumulaPuntos = .f.
                    lcCanje = .f.
                    lnTxFidelizada = 0
                    MESSAGEBOX("Error : No se pueden acumular puntos o hacer canjes.")
                    
                    
                CASE loHttp.Status = 401
                
                    lcAcumulaPuntos = .f.
                    lcCanje = .f.
                    lnTxFidelizada = 0
                    MESSAGEBOX("Error : Error em acceso a token.")
                
                CASE loHttp.Status = 500 
                
                    lnTxFidelizada = 1
                     lcMessage   = "Sus puntos bonus seran abonados en las proximas 24 horas "
                     
                    MESSAGEBOX("Error 500 : Error interno del servidor. La transacci�n fue marcada como fidelizada.")
                    
                    * Si es error 500, mostrar detalles adicionales si est�n disponibles
                    IF loHttp.Status = 500
                        i = 0
                        lnNumMessages = loJsonObject.SizeOfArray("messages")
                        DO WHILE i < lnNumMessages
                            loJsonObject.I = i
                            lcErrorCode = loJsonObject.StringOf("messages[i].code")
                            mensaje = loJsonObject.StringOf("messages[i].description")
                            MESSAGEBOX("Error 500 - C�digo: " + lcErrorCode + " Descripci�n: " + mensaje)
                            i = i + 1
                        ENDDO
                    ENDIF

                CASE loHttp.Status = 504
                
                  lnTxFidelizada = 1
                
                 lcMessage   = "Sus puntos bonus seran abonados en las proximas 24 horas "
                    * Manejar la indisponibilidad del programa de loyalty
                    i = 0
                    lcErrorCode = ""
                    lnNumMessages = loJsonObject.SizeOfArray("messages")
                    DO WHILE i < lnNumMessages
                        loJsonObject.I = i
                        lcErrorCode = loJsonObject.StringOf("messages[i].code")
                        
                        * Verificar si es un error del programa de loyalty
                        IF "504" $ lcErrorCode
                            MESSAGEBOX("Error de Indisponibilidad: " + loJsonObject.StringOf("messages[i].description"))
                        ENDIF
                        
                        i = i + 1
                    ENDDO
                
                OTHERWISE
                    i = 0
                    lcErrorCode = ""
                    lnNumMessages = loJsonObject.SizeOfArray("messages")
                    DO WHILE i < lnNumMessages
                        loJsonObject.I = i
                        lcErrorCode = loJsonObject.StringOf("messages[i].code")
                        mensaje = loJsonObject.StringOf("messages[i].description")
                        
                        MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + ": " + lcErrorCode + " >>  " + mensaje)
                        i = i + 1
                    ENDDO
                    
           


                    
                    
                   
            ENDCASE
        ENDIF
        
    CATCH TO loErr
        * Manejo de excepciones
        MESSAGEBOX("Error: " + loErr.Message)
    ENDTRY
ENDFUNC

* Funci�n auxiliar para extraer valores de un JSON (simulado en Visual FoxPro)
FUNCTION ExtractJsonValue
    PARAMETERS lcJson, lcKey

    LOCAL lcResult, lnStart, lnEnd

    * Buscar el valor de la clave en el JSON (simplificado)
    lcResult = ""
    lnStart = AT('"' + lcKey + '": "', lcJson)

    IF lnStart > 0
        lnStart = lnStart + LEN(lcKey) + 4
        lnEnd = AT('"', lcJson, lnStart)
        IF lnEnd > 0
            lcResult = SUBSTR(lcJson, lnStart, lnEnd - lnStart)
        ENDIF
    ENDIF

    RETURN lcResult
ENDFUNC
***

FUNCTION getFechaActual 

*Obtener la fecha y hora actual
lcDateTime = DATETIME()

* Separar los componentes de fecha y hora
lcYear  = STR(YEAR(lcDateTime), 4, 0)
lcMonth = PADL(ALLTRIM(STR(MONTH(lcDateTime), 2, 0)), 2, '0')
lcDay   = PADL(ALLTRIM(STR(DAY(lcDateTime), 2, 0)), 2, '0')

lcHour   = PADL(ALLTRIM(STR(HOUR(lcDateTime), 2, 0)), 2, '0')
lcMinute = PADL(ALLTRIM(STR(MINUTE(lcDateTime), 2, 0)), 2, '0')
lcSecond = PADL(ALLTRIM(STR(SEC(lcDateTime), 2, 0)), 2, '0')

* Construir el string en formato ISO 8601
lcFormattedDateTime = lcYear + "-" + lcMonth + "-" + lcDay + "T" + lcHour + ":" + lcMinute + ":" + lcSecond + "Z"



RETURN  lcFormattedDateTime  && Esto deber�a devolver "2024-08-15T14:45:30Z"
ENDFUNC 

FUNCTION getFechaActual1(fecha1)

*Obtener la fecha y hora actual
lcDateTime = fecha1

* Separar los componentes de fecha y hora
lcYear  = STR(YEAR(lcDateTime), 4, 0)
lcMonth = PADL(ALLTRIM(STR(MONTH(lcDateTime), 2, 0)), 2, '0')
lcDay   = PADL(ALLTRIM(STR(DAY(lcDateTime), 2, 0)), 2, '0')

lcHour   = PADL(ALLTRIM(STR(HOUR(lcDateTime), 2, 0)), 2, '0')
lcMinute = PADL(ALLTRIM(STR(MINUTE(lcDateTime), 2, 0)), 2, '0')
lcSecond = PADL(ALLTRIM(STR(SEC(lcDateTime), 2, 0)), 2, '0')

* Construir el string en formato ISO 8601
lcFormattedDateTime = lcYear + "-" + lcMonth + "-" + lcDay + "T" + lcHour + ":" + lcMinute + ":" + lcSecond + "Z"



RETURN  lcFormattedDateTime  && Esto deber�a devolver "2024-08-15T14:45:30Z"
ENDFUNC 


* convierte fcha iso to fecha hora 

FUNCTION getFechaTime(lcFechaISO)


lcTransactionDateISO = lcFechaISO  && Ejemplo de fecha ISO 8601
* Eliminar la "Z" al final y ajustar el formato

* Eliminar la "Z" al final
lcTransactionDateISO = LEFT(lcTransactionDateISO, 19)  && "2024-08-25T14:45:30"

* Reemplazar la "T" por un espacio
lcTransactionDateISO = STRTRAN(lcTransactionDateISO, "T", " ")  && "2024-08-25 14:45:30"

* Extraer la parte de la fecha y la hora
lcFecha = LEFT(lcTransactionDateISO, 10)  && "2024-08-25"
lcHora = RIGHT(lcTransactionDateISO, 8)  && "14:45:30"

* Separar el a�o, mes y d�a
lcAnio = LEFT(lcFecha, 4)  && "2024"
lcMes = SUBSTR(lcFecha, 6, 2)  && "08"
lcDia = RIGHT(lcFecha, 2)  && "25"

* Formatear la fecha como "dd/mm/yyyy"
lcFechaFormateada = lcDia + "/" + lcMes + "/" + lcAnio  && "25/08/2024"

* Unir la fecha formateada con la hora
lcFechaFinal = lcFechaFormateada + " " + lcHora  && "25/08/2024 14:45:30"

* Mostrar la fecha formateada

RETURN lcFechaFinal
ENDFUNC 



FUNCTION getFechaOnly(lcFechaISO)


lcTransactionDateISO = lcFechaISO  && Ejemplo de fecha ISO 8601
* Eliminar la "Z" al final y ajustar el formato

* Eliminar la "Z" al final
lcTransactionDateISO = LEFT(lcTransactionDateISO, 19)  && "2024-08-25T14:45:30"

* Reemplazar la "T" por un espacio
lcTransactionDateISO = STRTRAN(lcTransactionDateISO, "T", " ")  && "2024-08-25 14:45:30"

* Extraer la parte de la fecha y la hora
lcFecha = LEFT(lcTransactionDateISO, 10)  && "2024-08-25"
lcHora = RIGHT(lcTransactionDateISO, 8)  && "14:45:30"

* Separar el a�o, mes y d�a
lcAnio = LEFT(lcFecha, 4)  && "2024"
lcMes = SUBSTR(lcFecha, 6, 2)  && "08"
lcDia = RIGHT(lcFecha, 2)  && "25"

* Formatear la fecha como "dd/mm/yyyy"
lcFechaFormateada = lcDia + "/" + lcMes + "/" + lcAnio  && "25/08/2024"

* Unir la fecha formateada con la hora
lcFechaFinal = lcFechaFormateada  && "25/08/2024 14:45:30"

* Mostrar la fecha formateada

RETURN lcFechaFinal
ENDFUNC 