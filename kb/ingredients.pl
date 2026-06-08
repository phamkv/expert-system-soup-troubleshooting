:- module(ingredients, [
    contains/2,
    denatures_at/2,
    fat_content/2,
    key_emulsifier/2,
    key_ingredient/2,
    key_thickener/2
]).

% What ingredients contain (chemistry-level)
contains(egg_yolk, lecithin).
contains(egg_yolk, albumin).
contains(mustard, mucilage).
contains(lemon_juice, citric_acid).
contains(vinegar, acetic_acid).
contains(butter, milk_fat).
contains(cream, casein).
contains(cream, milk_fat).
contains(milk, milk_fat).
contains(milk, casein).
contains(flour, amylose).
contains(flour, amylopectin).
contains(cornstarch, amylose).
contains(cornstarch, amylopectin).
contains(arrowroot, amylose).
contains(arrowroot, amylopectin).
contains(gelatin, collagen).

% Temperature thresholds for protein denaturation
denatures_at(albumin, 65).
denatures_at(casein, 80).
denatures_at(lecithin, 70).

% Physical properties of ingredients
fat_content(butter, high).
fat_content(cream, medium).
fat_content(milk, low).

% Primary stabilizer per sauce
key_emulsifier(hollandaise, egg_yolk).
key_emulsifier(mayonnaise, egg_yolk).
key_emulsifier(vinaigrette, mustard).

key_ingredient(cream_sauce, cream).

key_thickener(gravy, flour).
key_thickener(bechamel, flour).