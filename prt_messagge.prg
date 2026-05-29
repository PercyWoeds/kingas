* Examine the values:
		i = 0
		
		DO WHILE i < lnNumPets
		    loResponseJson.I = i
		    ? STR(i) + ": " + loResponseJson.StringOf("messages[i].description")
		    i = i + 1
		ENDDO
		