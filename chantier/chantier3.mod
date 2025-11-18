/***********************************************************
* Ordonnancement de tâches pour un chantier de construction  
*
* Question 3
* Dans cette partie, on considère que les tâches sont incompatibles si elles ne peuvent pas être exécutées en même temps.
* Pour notre solution nous avons ajouté :
* - une liste de tâches incompatibles, Tache1 et Tache2 sont incompatibles
* - une contrainte qui vérifie que deux tâches incompatibles ne débutent pas en même temps

* Commande pour lancer le programme :
* $ oplrun chantier3.mod instances/instanceMaison3.dat
************************************************************/


/*********** Données de l'instance à traiter ***********/

// Completer ICI
  tuple Tache {
    string  code ;
    string nom ;
    int duree ;
    {string} apres ;
  }


  // tuple des taches incompatibles, c'est a dire qui ne peuvent pas etre executé en meme temp
  // Tache1 et Tache2 sont incompatibles
  tuple  Tache_Incompatible{
    string Tache1;
    string Tache2;
  }


  {Tache}  TachesChantier = ...;
  // la liste des taches incompatibles
  {Tache_Incompatible}     taches_incomp   = ...;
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
// la liste des durées des taches indexées par leur code
// durees["A"] = 3
int durees[codes] = [t.code : t.duree | t in TachesChantier];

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

// On minimise la durée totale du projet , ce qui est équivalent au moment de fin de la dernière tache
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

  // pour chaque tache incompatible
  forall(incom in taches_incomp){
    //deux taches incompatible ne doivent pas debuter en meme temp
    MomentFinTache[incom.Tache1] - durees[incom.Tache1] != MomentFinTache[incom.Tache2] - durees[incom.Tache2] ;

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
