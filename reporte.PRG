


lnfidelizado  = 0
lcMessage = "usted a ganado 0 puntos caneje ssssss"

LOCAL lcFileName, cLine, nHandle

lcFileName = "10092334.xtt"&& Ruta y nombre del archivo de texto
CREATE CURSOR TempData (linea C(254))  && Crear cursor temporal para las líneas del archivo

IF FILE(lcFileName)
    nHandle = FOPEN(lcFileName)  && Abrir el archivo de texto
    
    IF nHandle > 0  && Verificar si el archivo se abrió correctamente
        * Leer el archivo línea por línea y agregarlo al cursor si no está vacía
        DO WHILE !FEOF(nHandle)
            cLine = ALLTRIM(FGETS(nHandle))  && Leer y eliminar espacios en blanco de ambos lados
            
            IF NOT EMPTY(cLine)  && Verificar si la línea no está vacía
                INSERT INTO TempData VALUES (cLine)  && Insertar la línea en el cursor
            ENDIF
        ENDDO
        DELETE ALL FOR EMPTY(ALLTRIM(linea))
      
              
        FCLOSE(nHandle)  && Cerrar el archivo después de leer
    ELSE
        MESSAGEBOX("No se pudo abrir el archivo.", 16, "Error")
    ENDIF
ELSE
    MESSAGEBOX("El archivo no existe.", 16, "Error")
ENDIF

REPORT FORM ticket.frx preview
