# Règles du jeu de Songo

Document de référence pour le cahier des charges de l'application.

**Source :** Club Awalé, « Le Songo : règles du jeu », Ngoufo Gangnimaze
<https://www.clubawale.com/post/comment-jouer-le-songo>

**Conventions de lecture :**
- Les sections 1 à 9 reprennent les règles de la source, reformulées et structurées.
- Les mentions **[Déduction]** sont des conséquences logiques ajoutées pour le développement.
- La section 12 liste les points que la source ne tranche pas. Ils sont à valider avant de coder.

---

## 1. Présentation

Le Songo est un jeu de semailles pratiqué à l'origine par les Ekang (Eton, Béti, Bulu, Ewondo, etc.) du Cameroun, du Gabon et de Guinée équatoriale. Il ressemble à l'Awalé, mais ses règles sont différentes : il ne faut pas les confondre.

Plusieurs variantes existent. Ce document décrit la version la plus répandue chez les Ewondo et les Bulu, telle que présentée par Serge Mbarga Owona dans *Le jeu de Songo*.

## 2. Matériel et mise en place

| Élément | Valeur |
|---|---|
| Joueurs | 2 (appelés ici NORD et SUD) |
| Camps (territoires) | 2, un par joueur |
| Cases par camp | 7 |
| Graines par case au départ | 5 |
| Total de graines | 70 |
| Premier joueur | Libre, par exemple par tirage au sort |
| Tour de jeu | Alterné |

## 3. Plateau et numérotation

Plateau vu depuis le joueur SUD :

| | | | | | | | |
|---|---|---|---|---|---|---|---|
| **NORD** | N1 | N2 | N3 | N4 | N5 | N6 | N7 |
| **SUD** | S7 | S6 | S5 | S4 | S3 | S2 | S1 |

Pour chaque joueur, face à son propre camp :
- sa case **7** est à sa gauche ;
- sa case **1** est à sa droite.

La case adverse située **la plus à votre gauche** est la **case 1 de l'adversaire**.

## 4. Déroulement d'un tour

1. Le joueur choisit une case **non vide de son camp**.
2. Il ramasse **toutes** les graines de cette case.
3. Il les dépose **une à une**, dans les cases suivantes, sans en sauter.
4. Dans son camp, il avance de droite à gauche (vers sa case 7).
5. Dans le camp adverse, il avance de gauche à droite (de la case 1 vers la case 7 adverse).
6. Une fois la distribution terminée, on applique les prises, puis on vérifie la fin de partie.
7. La main passe à l'adversaire.

**Circuit de distribution :**

```
S1 → S2 → S3 → S4 → S5 → S6 → S7 → N1 → N2 → N3 → N4 → N5 → N6 → N7 → S1 → ...
```

### 4.1 Grande case : plus de 13 graines

Si la case jouée contient **14 graines ou plus** :
1. Le joueur fait un tour complet du plateau (13 graines), **sans remplir la case de départ**.
2. Il distribue le reste **uniquement dans le camp adverse**, à partir de sa case 1.
3. S'il reste encore des graines après la case 7 adverse, il recommence à la case 1 adverse, jusqu'à épuisement.

**Exemple :** SUD joue S3 contenant 16 graines.
- 13 graines : S4 à S7, N1 à N7, S1, S2.
- 3 graines restantes : N1, N2, N3.
- La dernière graine tombe en N3.

## 5. Prises (récoltes)

### 5.1 Prise simple

Une prise a lieu si **toutes** ces conditions sont réunies :
- la dernière graine tombe dans le **camp adverse** ;
- la case d'arrivée **n'est pas la case 1 adverse** ;
- cette case contient, **après** le dépôt, **2, 3 ou 4 graines** (elle en avait 1, 2 ou 3 avant).

Le joueur récolte alors toutes les graines de la case.

### 5.2 Prise à la chaîne

Après une prise, on remonte vers les cases **précédentes** du camp adverse. Chaque case qui contient 2, 3 ou 4 graines est aussi récoltée. **[Déduction]** La chaîne s'arrête à la première case qui ne remplit pas la condition, ou à la limite du camp adverse.

La **case 1 adverse peut être prise** si elle fait partie d'une chaîne commencée plus loin.

**Exemple :** SUD joue S5 contenant 4 graines. Avant le coup : N1 = 2, N2 = 1.
- Distribution : S6, S7, N1, N2.
- Après distribution : N1 = 3, N2 = 2.
- N2 est prise (2), puis N1 par la chaîne (3). SUD gagne **5 graines**.

(On suppose que NORD a d'autres graines ailleurs.)

### 5.3 Arrivée sur la case 1 adverse

| Situation | Résultat |
|---|---|
| Distribution simple qui se termine en case 1 adverse | Aucune prise, même avec 2, 3 ou 4 graines |
| Distribution qui se termine en case 1 adverse après au moins un tour complet (14, 21, 28, 35 graines, etc.) | Le joueur récolte **uniquement la dernière graine** distribuée |
| Case 1 adverse atteinte en remontant une chaîne | Ses graines peuvent être prises |

## 6. Solidarité

Quand **toutes les cases de l'adversaire sont vides**, le joueur est obligé de le « nourrir » :

1. Il doit jouer un coup qui apporte **au moins 7 graines** dans le camp adverse.
2. Si aucun coup ne le permet, il doit jouer celui qui en apporte **le maximum**.
3. Si **aucun coup** n'atteint le camp adverse, la partie s'arrête. Les graines restantes reviennent au propriétaire du camp où elles se trouvent.

**[Déduction]** Pour une case numéro `k` contenant `n` graines, le nombre de graines envoyées chez l'adversaire est :
- si `n ≤ 13` : `min(7, max(0, n - (7 - k)))` ;
- si `n ≥ 14` : `n - 6`.

## 7. Interdits

### 7.1 La case 7

Il est interdit d'utiliser sa **case 7** pour semer seulement **1 ou 2 graines** chez l'adversaire.

Si le joueur y est contraint (par exemple à cause de la solidarité), il joue le coup, mais **ces graines reviennent à l'adversaire**.

### 7.2 Vider le camp adverse

Il est interdit de vider complètement le camp adverse par une prise. Si un coup devait le faire, il est joué (les graines sont distribuées), mais **aucune prise n'est effectuée**.

## 8. Fin de partie

La partie s'arrête dès que l'un de ces cas se produit :

| Cas | Traitement des graines |
|---|---|
| Un joueur a récolté **au moins 40 graines** | Il gagne |
| Il reste **moins de 10 graines** sur le plateau | Les graines de chaque camp reviennent à son propriétaire |
| La **solidarité est impossible** (un camp est vide et l'adversaire ne peut pas l'alimenter) | Les graines restantes reviennent au propriétaire du camp où elles se trouvent |

## 9. Victoire et match nul

- **Victoire :** un joueur totalise au moins **40 graines sur 70**.
- **Match nul :** aucun joueur ne dépasse **39 graines**. Un score final de 38 à 32 est donc nul selon cette source.

---

## 10. Règles à intégrer au cahier des charges

| ID | Exigence | Section |
|---|---|---|
| RG-01 | Initialiser 2 camps de 7 cases avec 5 graines chacune, scores à 0 | 2 |
| RG-02 | Désigner le premier joueur (tirage au sort ou choix) | 2 |
| RG-03 | N'autoriser que les cases non vides du joueur actif | 4 |
| RG-04 | Distribuer les graines selon le circuit | 4 |
| RG-05 | Gérer les cases de 14 graines ou plus | 4.1 |
| RG-06 | Appliquer la prise simple | 5.1 |
| RG-07 | Appliquer la prise à la chaîne | 5.2 |
| RG-08 | Gérer les exceptions de la case 1 adverse | 5.3 |
| RG-09 | Filtrer les coups selon la solidarité | 6 |
| RG-10 | Gérer l'interdit de la case 7 | 7.1 |
| RG-11 | Annuler la prise qui viderait le camp adverse | 7.2 |
| RG-12 | Détecter les trois cas de fin de partie | 8 |
| RG-13 | Annoncer le vainqueur ou le match nul | 9 |
| RG-14 | Garantir à tout moment : graines du plateau + scores = 70 | Déduction |

### Fonctionnalités d'interface suggérées

Ces éléments ne viennent pas de la source. Ce sont des propositions.
- Surligner les coups autorisés et expliquer pourquoi un coup est refusé.
- Animer la distribution graine par graine.
- Afficher les scores, le joueur actif et le nombre de graines par case.
- Proposer un écran « Règles du jeu » et un message de fin de partie.

## 11. Algorithme d'un tour (proposition)

```
coups = cases non vides du joueur actif
si camp adverse vide :
    coups = coups apportant au moins 7 graines
    si aucun : coups apportant le maximum (> 0)
    si aucun : fin de partie
sinon :
    retirer le coup interdit de la case 7 (1 ou 2 graines), s'il existe un autre coup

jouer le coup choisi (distribution)

si coup contraint de la case 7 avec 1 ou 2 graines :
    donner ces graines au score adverse
sinon si dernière graine en case 1 adverse :
    si au moins 14 graines distribuées : récolter 1 graine
sinon si dernière graine chez l'adversaire et case à 2, 3 ou 4 :
    calculer la chaîne
    si la chaîne ne vide pas le camp adverse : récolter

vérifier la fin de partie
changer de joueur
```

## 12. Points à valider

| N° | Question | Proposition par défaut |
|---|---|---|
| Q1 | Case 7 avec 2 graines contraintes : les deux vont-elles directement au score adverse ? | Oui, immédiatement |
| Q2 | Une case 7 avec 3 graines ou plus est-elle libre ? | Oui |
| Q3 | La règle « récolter 1 graine » en case 1 s'applique-t-elle si elle viderait le camp adverse ? | Appliquer l'interdit 7.2 |
| Q4 | Après cette récolte d'une graine, peut-il y avoir une chaîne ? | Non |
| Q5 | La solidarité s'applique-t-elle aussi au joueur dont le propre camp vient d'être vidé, avant son tour ? | La vérifier au tour de l'adversaire du camp vide |
| Q6 | Si le joueur actif n'a aucune graine et que la solidarité ne s'applique pas, que se passe-t-il ? | Fin de partie |
| Q7 | Comment traiter une partie qui boucle sans fin ? | Nul par accord ou après répétition de positions |
| Q8 | Quelle variante retenir si les joueurs en connaissent une autre ? | Uniquement celle de ce document en version 1 |

## 13. Cas de test

| Test | Situation | Résultat attendu |
|---|---|---|
| T01 | Nouvelle partie | 14 cases à 5 graines, 70 au total |
| T02 | Début : SUD joue S1 | S2 à S6 passent à 6, S1 à 0, aucune prise |
| T03 | S3 avec 16 graines | S3 reste vide, dernière graine en N3 |
| T04 | Exemple de la section 5.2 | SUD gagne 5 graines |
| T05 | S7 avec 14 graines | Dernière graine en N1, SUD récolte 1 graine |
| T06 | Prise qui viderait NORD | Aucune prise |
| T07 | NORD vide, S7 = 7 et S1 = 2 | Seul S7 est autorisé |
| T08 | Un joueur atteint 40 graines | Fin immédiate, victoire |
| T09 | Moins de 10 graines sur le plateau | Fin, chacun reprend les graines de son camp |
