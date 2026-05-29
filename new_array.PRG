LOCAL lcStrJsonArray
LOCAL lcStrJsonObject
LOCAL loJsonArray
LOCAL i
LOCAL loJsonObj
LOCAL loJsonObject
LOCAL lnNumPets

lcStrJsonArray = '[{"name":"jack"},{"name":"john"},{"name":"joe"}]'

lcStrJsonObject = '{"pets2":[{"name":"jack"},{"name":"john"},{"name":"joe"}]}'

* A JSON array must be loaded using JsonArray:
loJsonArray = CreateObject('Chilkat_9_5_0.JsonArray')
loJsonArray.Load(lcStrJsonArray)

* Examine the values:
i = 0
DO WHILE i < loJsonArray.Size
    loJsonObj = loJsonArray.ObjectAt(i)
    ? STR(i) + ": " + loJsonObj.StringOf("name")
    RELEASE loJsonObj
    i = i + 1
ENDDO

* Output is:

* 	0: jack
* 	1: john
* 	2: joe

* A JSON object must be loaded using JsonObject
loJsonObject = CreateObject('Chilkat_9_5_0.JsonObject')
loJsonObject.Load(lcStrJsonObject)

* Examine the values:
i = 0
lnNumPets = loJsonObject.SizeOfArray("pets2")
DO WHILE i < lnNumPets
    loJsonObject.I = i
    ? STR(i) + ": " + loJsonObject.StringOf("pets2[i].name")
    i = i + 1
ENDDO

* Output is:

* 	0: jack
* 	1: john
* 	2: joe

RELEASE loJsonArray
RELEASE loJsonObject