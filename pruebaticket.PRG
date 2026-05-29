
* Cargar el contenido del archivo en un cursor temporal
LOCAL lcFileName, lcLine, lnLineNo
filetxt  = 
lcFileName = filetxt   && Nombre del archivo de texto
CREATE CURSOR TempData (linea C(254))  && Crear cursor temporal

IF FILE(lcFileName)
    lnLineNo = 1
    * Abrir el archivo de texto\lc
    
   
    
    STRTOFILE(lcFileName, lcFile)
    LOCAL nHandle, cLine
    nHandle = FOPEN(lcFileName)
    
    * Leer el archivo línea por línea y agregarlo al cursor
    DO WHILE !FEOF(nHandle)
        cLine = FGETS(nHandle)
        INSERT INTO TempData VALUES (ALLTRIM(cLine))  && Insertar cada línea en el cursor
        lnLineNo = lnLineNo + 1
    ENDDO
    
    FCLOSE(nHandle)
ELSE
    MESSAGEBOX("El archivo no existe", 16, "Error")
ENDIF


