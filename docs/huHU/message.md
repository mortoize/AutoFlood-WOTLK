# Üzenet és linkek

A küldendő üzenet egysoros, legfeljebb 255 UTF-8 bájt, a hyperlink teljes jelölésével együtt. A szerkesztő olvasáshoz tördel; az Enter elveszi a fókuszt, nem küld. Az üres szöveg, vezérlőkarakter, hibás UTF-8 vagy hosszabb üzenet csonkolás nélkül elutasított. A magyar ékezetes karakterek több bájtot használnak.

Fókuszáld az üzenetmezőt, majd Shift-kattints item-, spell-, craft- vagy achievement-linkre. Csak az addon látható, fókuszált mezője kapja a linket; a többi chat-/linkkezelő eredeti működése megmarad. A keretet túllépő link teljes egészében elutasított. Az előnézet a vázlatot mutatja. Futás közben az Alkalmazás veszi át a szerkesztést. A Küldés most futás alatt az aktív üzenetet, leállítva a vázlatot használja. A százalékjel változatlan. A szöveg a chat API-hoz kerül; nem fut macro vagy slash parancsként.
