Este archivo es una vitacora de cambios que iremos trabajando a diario, la forma de trababar serà la siguiente: Yo dejare la task aca bien descrita, Codex debe leér y analizar la task individual ya que pueden haber mas de una task, debera hacer su planificacion y documentacion correspondiente, aplicar la mejora y solo cuando Rey la autorice podra subir los cambios al remoto. 


Para los siguientes puntos lo primero que haras es el punto 6, despues debes hacer punto a punto hasta finalizar. 

**prmiera etapa finalizada.**

List Task:

1. Hay una pantalla que nace al dar clip en la pantalla "Clientes" se abre al dar dar clip sobre un cliente ya grabado, en esa pantalla hay una card "Resumen de Cuenta" ahía hay texto como por ejemplo: "Capital Total", Interés Mensual" entre otros textos que no se logran visualizar ya que su foretext es muy claro. Otro ejemplo lo encontras en la pantalla "Categorias de clientes" ahi hay un texto que dice:"Agrega categorias para clasificar a tus clientes" ese texto le pasa lo mismo, apenas se visualiza y una persona de edad o con problemas visuales , seguro no podra verlo ya que el texto es claro.

La tarea encomendada es, hacer una auditoria con respecto al punto uno, lo debes hacer sobre todo el inventario con el cual ya contamos de todos los componetes, y lo haras de esta forma: debes indentificar la causa, centralizar en caso que no este centralizado el color que se les aplica a cada uno de estos texto para que aplique un color negro ahumado y se propague sobre todas las pantallas, ese nuevo coloor negro ahumado debes agregarlo tanto al inventario como a la paleta de colores y dejarlo documentado. No quiero que la auditoria la hagas solo a las pantallas mencionadas, no debes asumir que las demas pantallas estan bien, no debes mentir, no debes dejar nada quemado(harcodeado).

 2. Existen campos en los cuales en vez de tener un placeholder, tiene texto que simulan placeholder, pero a nivel funcional no lo son, ejemplo concreto: en la pantalla GESTION MONETARIA ahi en el campo CAPITAL DISPONIBLE PARA PRESTAR ahi no es un placeholder real , por que el usuario tiene que borrar el placeholder para poder agregar el monto.

 La tarea es hacer una auditoria para indentificar este mismo caso en otras pantallas, no debes asumir que solo esa pantalla tiene ese defecto, no debes mentir.

 3. En la pantalla crear y editar plan de pago, hay una incongruencia, en el apartado de datos financieros ahi si selecciono NIO como MONEDA DEL PRESTAMO los campos MONTO MINIMO Y MAXIMO deberia cambiar el texto o signno de moneda Pero esta quedando permanentemente "$" y debe ser dinamico segun la MONEDA DEL PRESTAMO seleccionada.

 Debes auditar en que otra pantalla esta ocurriendo lo mismo y corregirlo, nunca debes asumir que en las demas pantalla esta bien. no debes mentir.

 4. EN la pantalla NUEVO PRESTAMO  en el campo FECHA DE DESEMBOLSO ese campo tiene un icono de un lapiz que sirve para que el usuario edite la fecha de desembolso, ese icono tiene un color muy claro , y no se visualiza bien.

 Debes hacer una auditoria en todas las pantallas para determinar que otros componentes tienen el mismo problema y corregirlo. No debes asumir que solo esa pantalla tiene el problema. no debes mentir.

 5. Debes aplicar la rules que impone que no pueden existir carhivos con mas de 300 lineas de codigo.

 6. Debes Leé y analizar y aplicar las rules.md que estan en .agent, YA Que estos puntos no estarian saliendo en este momento , si desde el principio las hubieses seguido y aplicado, pero me has desobedecido y por eso tenemos estos problemas.

esto que te dire no sostituye las rules.md si no que estoy tratando de hacerte entrar en razon y quiero que te comprometas, mira! mis aplcaciones como este "Prestazo" quiero que ganticemos un proyecto bien estructurado y facil de mantener, quiero que se apliquen los buenos principios de progamacion , como por ejemplo la reutilizacion y centralizaciones de codigo(componentes) , facil lectura del coigo, documentacion de todo para garantizar que cualquiera pueda entender el proyecto. 




**Segunda etapa. FINALIZADA**

En esta segunda etapa vamos a atacar los siguientes puntos resultado de las pruebas QA hechas a la ultima version ya con los 6 puntos de la primera etapa finalizada.

1. Pantalla CALCULADORA DE DIVISAS, el campo DE, ahi esa lista desplegable no esta actualizada, nosotros anteriormente hicimos un componente compartido para mostrar las monedas disponibles, ese componete es mas pro, ya que cuenta hasta con un buscador, mientras que el que se esta levantando ahi en ese campo es una version inicial que ni buscador tiene. 

Debes identificar la pantalla y el componente del que te hablo y aplicar la mejora que seria basicamente hacer que se le vante nuestro componente compartido y deves hacer una auditoria sobre todo el inventario de componentes para identificar casos en donde tengamos el mismo caso, no debes asumir que el problema esta solo en la pantalla mencionada, no debes mentir y decir o dar por finalizada este punto sin antes auditar todo y aplicar correcciones escalables.

2. Necesito hagas una auditoria a todos los componentes del sistema donde se muestre al usuario un monto monetario, y que se este mostrando el monto sin separadores de miles, una vez indentificados, haras una proceso centralizado en caso de que no exista aun y este proceso se encargara de tomar todo monto y aplicarle formato correcto para separar miles y puntos decimales.

3. Se encontro que hay un monton de pantallas en donde los textos estan apareciendo con caracteres especiales como por ejemplo en la pantalla de FRECUENCIAS DE PAGO.

Para este caso tambien debes hacer una auditoria para localizar todos los casos y corregirlos ya que son todas las patanllas que presentan este problema.

4. encontre un caso en la pantalla REGISTRAR PAGO en el campo TOTAL APLICADO ese campo en modo oscuro el monto tiene un color apagado y no se ve casi, me llama la atencion por que en l aprimer etapa este caso habia quedado cerrado, Asi que debes hacer una auditoria para encontrar casos como este y aplicar mejoras, y no es simplemente ponerle un color claro y ya, no! recordad que nuestra filosofia es centraliar todo y seguir las rules.md debes ver el esquema de ese campo y ver por que tiene ese color haber si se te quedo fuera en la primer etapa y buscar casos similares, no debes asumir que solo es ese campo, ni minimizar el problema.



**Tercer etapa**

**Tercera etapa. FINALIZADA**

1. Modificar el apartado de ACERCA DE ubicado en AJUSTES, lo vas a dejar igualito a Vaultix , para dejarlo identico ve a C:\Users\reyre\Aplicaciones\VaulTix  ahi esta el proyecto de vaultix , busca esa secion y ve como esta para que lo dejes igua, lo que pasa es que debo estandarizar mis productos y todos deben decir lo mismo en esa parte. Cuando digo dejarlo igual me refiero a texto, debes mantener el estilo de prestazo y no copiar estilo de vaultix
