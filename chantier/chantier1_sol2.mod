/***********************************************************
* Ordonnancement de tâches pour un chantier de construction  
*
* Question 1
* Dans cette deuxieme solution de la premeiere question, on
* utilise des variables de décision pour le temps de début au lieu
* le temps de fin de la premiere solution.
************************************************************/


/*********** Données de l'instance à traiter ***********/
  tuple Tache {
    string  code;
    string nom;
    int duree;
    {string} precedences;
  }

  // Liste des tâches du chantier
  {Tache}  TachesChantier = ...;

/********************* Prétraitement **********************/
// represente la durée totale maximale du chantier, c'est me cas quand toutes les taches sont enchainées
int dureeTotalMax = sum( t in TachesChantier) t.duree;

// represente la durée totale minimale du chantier, c'est me cas quand toutes les taches sont paralleles la durée de chantier est la durée de la tache la plus longue
int dureeTotalMin = max( t in TachesChantier) t.duree;

// represente la liste des codes des taches
{string} listeCodes =  {t.code | t in TachesChantier};

// represente la liste des durées des taches indexées par leur code
int dureesTaches[listeCodes] = [t.code : t.duree | t in TachesChantier];

/************************ Modèle **************************/
// represente le temps de début de chaque tache, ca varie entre 0 et la durée totale maximale du chantier
dvar int DebutTaches[listeCodes] in 0..dureeTotalMax;

// represente le temps de fin de chantier, ca varie entre
// la durée totale minimale et la durée totale maximale du chantier
// minimal car on peut avoir des taches paralleles
// maximal car on peut avoir des taches enchainées
dvar int dureeTotale in dureeTotalMin..dureeTotalMax;

// On cherche à minimiser la durée totale du chantier
minimize dureeTotale;

subject to{
  // la durée totale du chantier est la plus grande durée de début des taches + la durée de la tache
  dureeTotale == max(t in TachesChantier) (DebutTaches[t.code] + dureesTaches[t.code]);

  // pour chaque tache
  forall(t in TachesChantier){
    // pour chaque tache precedente de t
    forall(tPrecedentes in t.precedences){
      // le temps de début de cette tache doit etre superieur ou egal au temps de fin de la tache precedente
      // c'est a dire que la tache t ne peut pas commencer avant la fin de la tache tPrecedentes
      // c-a-d debut de t >= début de la tache precedente + la durée de la tache precedente
      DebutTaches[t.code] >= DebutTaches[tPrecedentes] + dureesTaches[tPrecedentes];
    }
  }
}


/******************** Post-traitement **********************/

execute {
  for(var tache in TachesChantier){
    var code = tache.code;
    var debut_tache = DebutTaches[code];
    var fin_tache = debut_tache + tache.duree;

    write(code,"  ");
    for(var i in temps) {
      if(i >= debut_tache && i < fin_tache){
        if(i == debut_tache){write("|")}
        write("-")
      }else{
        if(i == fin_tache){write(">")}
        write(" ")
      }
    }
    writeln("");
  }
}