

FUNCTION getFechaActual 

*Obtener la fecha y hora actual
lcDateTime = DATETIME()

* Separar los componentes de fecha y hora
lcYear  = STR(YEAR(lcDateTime), 4, 0)
lcMonth = PADL(ALLTRIM(STR(MONTH(lcDateTime), 2, 0)), 2, '0')
lcDay   = PADL(ALLTRIM(STR(DAY(lcDateTime), 2, 0)), 2, '0')

lcHour   = PADL(ALLTRIM(STR(HOUR(lcDateTime), 2, 0)), 2, '0')
lcMinute = PADL(ALLTRIM(STR(MINUTE(lcDateTime), 2, 0)), 2, '0')
lcSecond = PADL(ALLTRIM(STR(SEC(lcDateTime), 2, 0)), 2, '0')

* Construir el string en formato ISO 8601
lcFormattedDateTime = lcYear + "-" + lcMonth + "-" + lcDay + "T" + lcHour + ":" + lcMinute + ":" + lcSecond + "Z"



RETURN  lcFormattedDateTime  && Esto debería devolver "2024-08-15T14:45:30Z"
ENDFUNC 

