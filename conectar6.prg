set proc to libreria 
PUBLIC _numero_conexion
nombre_servidor ='\\SERVHIDRO\SQLEXPRESS'
nombre_base_datos ='XPUMP_DB'
nombre_usuario ='sa'
clave_usuario ='Peru.com'

BaseDatos = conectar_base_datos(nombre_servidor,nombre_base_datos,nombre_usuario,clave_usuario)

lcCara = '1' 
lcFecha = "2020/06/30"

aSql =	SQLExec(_numero_conexion,  "SELECT TOP 1000 [nId_CierreTurno]
      ,[nId_Surtidor]
      ,[nId_Mangueras]
      ,[nId_Producto]
      ,[nId_Tanque]
      ,[dPrecio_Producto]
      ,[dContometroInicial_Manguera]
      ,[dContometroActual_Manguera]
      ,[dTotGalVendido_Manguera]
      ,[dNoContabilizado_Manguera]
      ,[dStockActual]
      ,[fFechaProceso_CierreTurno]
  FROM [XPUMP_DB].[dbo].[CierreTurno] WHERE nId_CierreTurno = 176 "   , "tempo"  )	

sele Tempo
GO TOP
COPY TO c:\pventa\tmpset196
USE c:\pventa\tmpset196
COPY TO c:\pventa\TMPSETxls TYPE xls
USE



=SQLDISCONNECT(_numero_conexion) 




