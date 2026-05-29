  
  
  
  **************************************************
  
  ***GETEQUIVALENCEFACTOR
  **************************************************
     
* Función para obtener el balance
FUNCTION promotion_active
 

    LOCAL lcToken, loHttp, lcUrl, lcResponseText

    * Llamar a la función para obtener el Access Token
    lcToken = access_token
    
    IF EMPTY(lcToken)
        MessageBox("No se pudo obtener el Access Token.")
        RETURN
    ENDIF

    * Crear un objeto HTTP
    loHttp = CreateObject("WinHttp.WinHttpRequest.5.1")

TRY 
    * Configurar la URL con los parámetros de la solicitud

            lcUrl = "https://connections.primax.com/transactions/api/v3/Promotion/Active"
  
     

    * Abrir la solicitud HTTP GET
    loHttp.Open("GET", lcUrl, .F.)

    * Agregar los headers necesarios
    loHttp.SetRequestHeader("Ocp-Apim-Subscription-Key", "5d51a7ef5264416bbe167d4496153660")
    loHttp.SetRequestHeader("X-country-Id", "1")
    loHttp.SetRequestHeader("X-commerce-type-Id", "1")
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
        
        
					  
		
				lcPromoName = loJsonObject.StringOf("data.promoName")
				lcDescripPromo = loJsonObject.StringOf("data.description")
				
				lcPrize = loJsonObject.StringOf("data.prize")
				lcLandingPage = loJsonObject.StringOf("data.landingPageUrl")
				
				lcValidFrom = loJsonObject.StringOf("data.validFrom")
				lcValidTo   = loJsonObject.StringOf("data.validTo")

				* --- FORMATEAR SOLO FECHA ---
				IF !EMPTY(lcValidFrom) AND lcValidFrom <> "null"
				lcIso = LEFT(lcValidFrom, 10)        && "2025-05-01"
				lcValidFromFmt = SUBSTR(lcIso,9,2) + "/" + SUBSTR(lcIso,6,2) + "/" + LEFT(lcIso,4)
				ELSE
				lcValidFromFmt = ""
				ENDIF

				IF !EMPTY(lcValidTo) AND lcValidTo <> "null"
				lcIso = LEFT(lcValidTo, 10)
				lcValidToFmt = SUBSTR(lcIso,9,2) + "/" + SUBSTR(lcIso,6,2) + "/" + LEFT(lcIso,4)
				ELSE
				lcValidToFmt = ""
				ENDIF

				





         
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
		lnNumPets = loJsonObject.SizeOfArray("messages")
		DO WHILE i < lnNumPets
		    loJsonObject.I = i
		     mensaje = loJsonObject.StringOf("messages[i].description")
		       MESSAGEBOX("Error " + TRANSFORM(loHttp.Status) + ": " + mensaje )
		    i = i + 1
		ENDDO


                 
                    
            ENDCASE
        ENDIF

    
    CATCH TO loErr
        * Manejo de excepciones en caso de fallo
        MESSAGEBOX("Error: " + loErr.Message)
    ENDTRY
ENDFUNC
