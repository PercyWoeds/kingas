CLOSE DATABASES all

set proc to libreria 
PUBLIC _numero_conexion
nombre_servidor ='SERVHIDRO\SQLEXPRESS'
nombre_base_datos ='XPUMP_DB'
nombre_usuario ='sa'
clave_usuario ='Peru.com'

BaseDatos = conectar_base_datos(nombre_servidor,nombre_base_datos,nombre_usuario,clave_usuario)

lcCara = '1' 
lcFecha = "2020/06/30"

aSql =	SQLExec(_numero_conexion,  "SELECT * FROM cierreturno WHERE NTURNO_JOURNAL  >= 1 and NTURNO_JOURNAL  <= 1004 "   , "tempo"  )	

sele Tempo
GO TOP
COPY TO c:\pventa\tmpset196
USE c:\pventa\tmpset196
COPY TO c:\pventa\TMPSETxls TYPE xls
USE



=SQLDISCONNECT(_numero_conexion) 




