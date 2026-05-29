* Cargar el contenido del archivo en un cursor temporal
LOCAL lcFileName, lcLine, lnLineNo, nHandle, cLine

lcFileName = "06102146.xtt"  && Ruta y nombre del archivo de texto
CREATE CURSOR TempData (linea C(254))  && Crear cursor temporal para las líneas del archivo

IF FILE(lcFileName)
    lnLineNo = 1
    nHandle = FOPEN(lcFileName)  && Abrir el archivo de texto
    
    IF nHandle > 0  && Verificar si el archivo se abrió correctamente
        * Leer el archivo línea por línea y agregarlo al cursor
        DO WHILE !FEOF(nHandle)
            cLine = FGETS(nHandle)  && Leer una línea del archivo
            INSERT INTO TempData VALUES (ALLTRIM(cLine))  && Insertar la línea en el cursor
            lnLineNo = lnLineNo + 1
        ENDDO
        
        FCLOSE(nHandle)  && Cerrar el archivo después de leer
    ELSE
        MESSAGEBOX("No se pudo abrir el archivo.", 16, "Error")
    ENDIF
ELSE
    MESSAGEBOX("El archivo no existe.", 16, "Error")
ENDIF
	lnfidelizado = .t.
	
	
	
	SELECT tempdata
	BROWSE
	GO TOP 
	
	REPORT FORM ticket.frx preview

