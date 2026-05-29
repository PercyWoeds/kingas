*-- DniReniecUtils.prg
*-- Requiere Chilkat o JSON parser compatible (puedes usar VfpJson si no tienes Chilkat)
FUNCTION ConsultarDniRENIEC(tcDni)
    LOCAL loResult, lcToken, lcUrl, loXmlHttp
    
    

			Set Procedure To qdFoxJson
			JsonStart()

    loResult = .NULL.

    IF EMPTY(tcDni) OR LEN(ALLTRIM(tcDni)) <> 8
        MESSAGEBOX("DNI inválido", 48, "Error")
        RETURN .NULL.
    ENDIF

     lcToken = "sk_9230.bxcSw1BGu7GeIA1p3gfjDYQrnBlkpNan" && Reemplaza con tu token vÃ¡lido
  
    lcUrl = "https://api.decolecta.com/v1/reniec/dni?numero=" + ALLTRIM(tcDni)

    loXmlHttp = CREATEOBJECT("MSXML2.XMLHTTP.6.0")
    loXmlHttp.Open("GET", lcUrl, .F.)
    loXmlHttp.setRequestHeader("Authorization", "Bearer " + lcToken)
    loXmlHttp.setRequestHeader("Content-Type", "application/json")
    loXmlHttp.Send()

    IF loXmlHttp.Status <> 200
        MESSAGEBOX("Error HTTP: " + TRANSFORM(loXmlHttp.Status), 16, "Error")
        RETURN .NULL.
    ENDIF

    * Aquí se usa el mismo parser que tú usas en tu SCX
    loResult = Json.Parse(loXmlHttp.ResponseText)

    RETURN loResult
ENDFUNC


PROCEDURE LlenarCamposDniReniec(toForm)
    LOCAL loDatosDni, lcNombres, lcApellidoP, lcApellidoM, lcNombreCompleto

    loDatosDni = ConsultarDniRENIEC(ALLTRIM(toForm.txtDni.Value))
  

    IF VARTYPE(loDatosDni) = "O"
        *-- Leer campos individuales
       
        lcNombres     = IIF(VARTYPE(loDatosDni.first_name) = "C", loDatosDni.first_name, "")
        lcApellidoP   = IIF(VARTYPE(loDatosDni.first_last_name) = "C", loDatosDni.first_last_name, "")
        lcApellidoM   = IIF(VARTYPE(loDatosDni.second_last_name) = "C", loDatosDni.second_last_name, "")

        *-- Concatenar en formato "ApellidoPaterno ApellidoMaterno, Nombres"
        lcNombreCompleto = ALLTRIM(lcApellidoP + " " + lcApellidoM + " " + lcNombres)
	   WAIT WINDOW "Procesando informacion en Reniec...." NOWAIT 
        *-- Mostrar en text9
        toForm.txtNameBoleta.ReadOnly = .T.
        toForm.txtNameBoleta.Value = lcNombreCompleto

    ELSE
        *-- Si hubo error, permitir ingreso manual
        IF MESSAGEBOX("¿Desea ingresar los datos manualmente?", 36, "Fallo en consulta") = 6
            toForm.txtNameBoleta.ReadOnly = .F.
            toForm.txtNameBoleta.Value = ""
            toForm.txtNameBoleta.setfocus 
            toForm.txtNameBoleta.enabled = .t.
            
            
            
        ENDIF
    ENDIF
ENDPROC


FUNCTION CreateUtf8Sb(tcTexto)
    LOCAL loSb
    loSb = CREATEOBJECT("Chilkat_9_5_0.StringBuilder")
    loSb.Append(tcTexto)
    loSb.Encode("utf-8","utf-8") && Normaliza a UTF-8
    RETURN loSb
ENDFUNC
