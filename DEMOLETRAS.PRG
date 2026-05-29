* Dejar solo los dígitos de la serie

LCSERIE = "BB01"
LCNUMERO = "001234"
lcSoloDigitos = CHRTRAN(lcSerie, "ABCDEFGHIJKLMNOPQRSTUVWXYZ", "")

* Concatenar
lcComprobante = lcSoloDigitos + lcNumero
?lcComprobante 