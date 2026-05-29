SET PROCEDURE TO libreriaapi 

set decimal to 10
SET PROCEDURE TO json.prg ADDITIVE


oJson = newObject('json')

clear
oPerson = json_decode(' { "name":"Ignacio" , "lastname":"Gutierrez", "age":33 } ')
if not empty(json_getErrorMsg())
	? 'Error in decode:'+json_getErrorMsg())
	return
ENDIF

? oPerson.get('name') , oPerson.get('lastname')

obj = oJson.decode('{"jsonrpc":"1.0", "id":1, "method":"sumArray", "params":[3.1415,2.14,10],"version":1.0}')
? obj.get('jsonrpc'), obj._jsonrpc
? obj.get('id'), obj._id
? obj.get('method'), obj._method
? obj._Params.array[1], obj._Params.get(1)


var data = json_decode(' { "pages": [ { "name": "página1", "elements": [ { "type": "text", "name": "pregunta1" } ] } ] }');

for(var i = 0; i < data.pages.length;i++)
{
  console.log(data.pages[i].name);
}