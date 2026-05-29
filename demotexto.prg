lin = 1

DIMENSION laLineas[1]
laLineas = WordWrap(lcDescripPromo, 42)

FOR i = 1 TO ALEN(laLineas)
		
    @ lin,0 SAY laLineas[i]
    ?laLineas[i]
    lin = lin + 1
ENDFOR
