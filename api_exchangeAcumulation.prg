CLEAR

SET PROCEDURE TO libreriaAPI

LOCAL lcTransactionDate, lcCommerceCode, lcPosId, lcIdentifier, lnIdentifierType, lcUserName

 * Configurar los parámetros
 lcTransactionDate = "2024-08-15T22:00:00.123"
 lcCommerceCode = "010307"
 lcPosId = "000010"
 lcIdentifier = "10383450"
 lnIdentifierType = 1
 lcUserName = "KINGAS"
 * Llamar a la función
* GetBalance(lcTransactionDate, lcCommerceCode, lcPosId, lcIdentifier, lnIdentifierType, lcUserName)
* PARAMETERS transactionDate, commerceCode, posId, identifier, identifierType

DO GetBalance WITH lcTransactionDate,lcCommerceCode,lcPosId,lcIdentifier,lnIdentifierType,lcUserName





