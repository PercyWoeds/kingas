CLEAR


loProduct = CreateObject('Chilkat_9_5_0.JsonObject')

SELECT mo01i
GO top
 


DO WHILE !EOF()

   lnIndex = RECNO() - 1  && Para empezar desde 0 como índice en JSON
 
   
    * Agregar rol
    loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productCode",  mo01i.product_Code)
      
    * Agregar viewable_for_sharing
    loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productQuantity", STR(mo01i.cantidad,10,2))
    
    * Agregar eula_create_date
    loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productTotalAmount",  STR(mo01i.importe,10,2))

     loProduct.UpdateString("transactionDetails[" + ALLTRIM(STR(lnIndex)) + "].productDescription", mo01i.nom_prod)
	

IF !EOF()
	SKIP 
ELSE
	EXIT 
ENDIF 

ENDDO 
? loProduct.Emit()
? loProduct