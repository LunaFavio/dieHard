/*
McClane tiene mucha resaca y está siendo atormentado por un tal Simon (Saimon) que lo obliga a moverse por todo New York 
invitándolo a jugar al famoso juego de “Simon dice”, bajo la amenaza de hacer explotar bombas en caso de no obedecer. 
Llamó al S.T.O.P (Spastic Team Of Programmers) para que lo ayuden a resolver el problema.

Las órdenes que da este malvado señor Simon las tenemos representadas por un predicado simonDice/2 que relaciona 
una “orden” con una lista de personas involucradas que terminan realizando dicha orden.
*/

% irA(lugar, barrio)) /  irA(calle1, calle2, barrio)) / hacer(accion, barrio)
simonDice(irA(calle138, amsterdam, harlem), [mcClane]). 
simonDice(hacer(vestirCartel, harlem), [mcClane]).
simonDice(irA(west72nd, broadway, upperWestSide), [mcClane, zeus]).
simonDice(hacer(resolverAcertijo, upperWestSide), [mcClane, zeus]).
simonDice(irA(wallStreetStation, worldTradeCenter), [mcClane, zeus]).
simonDice(hacer(atenderTelefono, worldTradeCenter), [zeus]).
simonDice(irA(tompkinsSquarePark, eastVillage), [mcClane, zeus]).
simonDice(hacer(desarmarBomba, eastVillage), [mcClane, zeus]).
simonDice(irA(yankeeStadium, bronx), [zeus]).




/*
Y también contamos con la información de todos los ataques que realiza Simon, separados de forma tal de identificar las amenazas de bomba, 
de las que realmente explotaron. Las amenazas se representan con el barrio y el tiempo que duraron.

En Sixth Avenue hubo una explosión.
En Chinatown solo hubo una amenaza que duró 5 horas.
En Upper West Side la amenaza duró 2 horas.
Hubo una explosión en World Trade Center y otra en un bote.
En la escuela de Arthur hubo una amenaza durante 3 horas.
A partir de ésta información se pide resolver los siguientes requerimientos:

Nota: Tener en cuenta que todos los predicados deben ser inversibles salvo que se indique lo contrario.
*/

/*
Barrios y personas
a) Relacionar a la persona y al barrio si esa persona estuvo en ese barrio.
pasoPor(Persona, Barrio).
Persona = mcClane
Barrio = harlem
*/

pasoPor(Persona,Barrio):-
    simonDice(irA(_,_,Barrio), Personas),
    member(Persona, Personas).

pasoPor(Persona,Barrio):-
    simonDice(irA(_,Barrio), Personas),
    member(Persona, Personas).

pasoPor(Persona,Barrio):-
    simonDice(hacer(_,Barrio), Personas),
    member(Persona, Personas).

persona(Persona):-
    distinct(Persona,pasoPor(Persona,_)).


%b) Relacionar a una persona con todos los barrios por los que pasó, sin repetir.

pasoPorBarrios(Persona,BarriosSinRepetir):-
    persona(Persona),
    findall(Barrio, pasoPor(Persona,Barrio), Barrios),
    list_to_set(Barrios,BarriosSinRepetir).

/*
Conocer:
a) A un posible culpable de atentado en un barrio, que es una persona que estuvo en un barrio en el cual hubo una explosión.

(explosion(Lugar).
(amenaza(Lugar, Tiempo).
*/
explosion(sixthAvenue).
explosion(worldTradeCenter).
explosion(bote).

amenaza(chinatown,5).
amenaza(upperWestSide,2).
amenaza(escuelaDeArthur,3).

posibleCulpable(Persona,Barrio):-
    persona(Persona),
    explosion(Barrio),
    pasoPor(Persona,Barrio).

%b) Si un barrio dado explotó por culpa de McClane, que se cumple cuando ese barrio explotó y McClane fue el único que estuvo ahí.

fueCulpaMcClane(Barrio):-
    posibleCulpable(mcClane, Barrio),
    not((posibleCulpable(Persona, Barrio), Persona \= mcClane)).

culpaMcClaneV2(Barrio):-
    explosion(Barrio),
    findall(Persona, posibleCulpable(Persona,Barrio),Culpables),
    list_to_set(Culpables,[mcClane]).

/*3)
Quién es afortunado, que es aquel que estuvo en barrios amenazados por un total de al menos 8 horas 
(entre todos los barrios), pero en ninguno que haya explotado.
*/
maplistN(_, [], []).
maplistN(PredicadoTransformador, [Orig|Origs], [Transf|Transfs]):-
     call(PredicadoTransformador, Orig, Transf),
     maplistN(PredicadoTransformador, Origs, Transfs).

filter(Criterio, ListaOriginal, ListaNueva):-
   findall(Elem, 
           (member(Elem, ListaOriginal), call(Criterio, Elem)),
           ListaNueva).


afortunado(Persona):-
    persona(Persona),
    not(posibleCulpable(Persona,_)),
    tiempoTotalAmenazado(Persona,TiempoTotal),
    TiempoTotal >= 8.

tiempoTotalAmenazado(Persona,TiempoTotal):-
    findall(Tiempo,(pasoPor(Persona,Barrio), amenaza(Barrio,Tiempo)), Tiempos),
    sumlist(Tiempos,TiempoTotal).

/*4)
El jefe quiere poder hacer la siguiente consulta:
?- puedoEcharA(mcClane).
Y, si no lo puede echar, quiere poder volver a preguntar para saber a quién puede echar.
El jefe puede echar a cualquiera que, en todos los barrios que estuvo, o bien hubo explosiones 
o bien el barrio estuvo amenazado por al menos 3 horas.
*/

puedoEcharA(Persona):-
    persona(Persona),
    forall(pasoPor(Persona,Barrio),condiciones(Barrio)).

condiciones(Barrio):-
    explosion(Barrio).

condiciones(Barrio):-
    amenaza(Barrio,Tiempo),
    Tiempo >= 3.

