/***********************************************************
* Ordonnancement de tâches pour un chantier de construction  
*
* Question 1
* la solution est de minimiser le moment de fin de la dernière tache
* ce qui est équivalent à minimiser la durée totale du projet
* Donc on minimise le maximum des moments de fin de taches
* Exemple :
* Si un chantier avec deux taches {A, B} une tache A ce termine a t = 10 et une tache B a t = 15
* le moment de fin de la dernière tache est 15
* la durée totale du projet est 15
* A |---------->     |
* B |--------------->|

* Commande pour lancer le programme :
* $ oplrun chantier1.mod instances/instanceMaison.dat
************************************************************/


/*********** Données de l'instance à traiter ***********/

// Completer ICI
  tuple Tache {
    string  code ;
    string nom ;
    int duree ;
    {string} apres ;
  }


  {Tache}  TachesChantier = ...;
// ^
// +--- et là !

/********************* Prétraitement **********************/

//TODO - Extraction des informations utiles à partir des données brutes
//       au fur et à mesur de vos besoin
//		 dépend de la façon dont vous construisez votre modèle ci-dessous)

// la durée minimale d'un chantier
int dureeMin = min( t in TachesChantier) t.duree ; 

// la durée maximale d'un chantier, c'est la somme des durées des taches
// (Au pire, toutes les taches sont exécutées séquentiellement)
int sumDuree = sum( t in TachesChantier) t.duree ;

// la liste des codes des taches
{string} codes =  {t.code | t in TachesChantier};
/************************ Modèle **************************/

// - Variables de décisions et domaines

// ce range est utile pour l'affichage
range intTempAffichage = 0..sumDuree;

//Lintervalle de temp dans laquelle se termine les taches
//Au pire toute les taches sont executé a la suite , donc c'est la somme de toute les duree
//Au mieux , la tache la plus courte est executé au moment 0 
range  intervaleTempFin = dureeMin..sumDuree;


//Moments de la fin de chaque tache, indexé par les codes des taches
dvar int MomentFinTache[codes]  in  intervaleTempFin ;


//  - Objectif et Contraintes

//On minimise la durée totale du projet , ce qui est équivalent au moment de fin de la dernière tache
// C'est a dire , le maximum des moments de fins de taches
minimize
 max(m in codes) MomentFinTache[m];


subject to{
  //Pour chaque tache
  forall(tache in TachesChantier){
    //Pour chaque tache qui doit précéder cette tache
    forall(taches_precedente in tache.apres){
      //Le moment de début de la tache = moment fin - duree , doit être supérieur ou égal au moment de la fin des taches qui doivent la précéder
      (MomentFinTache[tache.code] - tache.duree) >=  MomentFinTache[taches_precedente];
    }
    //Une tache ne peut se terminer avant sa duree
    MomentFinTache[tache.code] >= tache.duree ;
  }
}


/******************** Post-traitement **********************/

//  - Affichage de la solution

execute {
  for(var tache in TachesChantier){
    var code = tache.code
    var fin_tache = MomentFinTache[code];
    var debut_tache = fin_tache - tache.duree

    write(code,"  ");
    for(var i in intTempAffichage) {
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

// Afficher pour chaque tâche toutes les informations pertinentes
