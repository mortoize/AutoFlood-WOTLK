# Időzítés és vázlatok

Az alapidőköz 60, a minimum 10 egész másodperc. A futó közlemény saját szöveg-, cél- és időköz-pillanatképet tart. Az Alkalmazás ellenőrzi és cseréli ezt, majd új teljes időközt indít. Leállítva az Alkalmazás ellenőrzi és visszaigazolja a vázlatot, küldés indítása nélkül. A mentés és szerkesztés nem küld; másik cél választása leállít.

A Küldés most egyetlen üzenetet kér, és újraindítja a futó időközt. Közös küldési kapu akadályozza meg, hogy a timer és a kézi kattintás ugyanabban a másodpercben két kérést adjon. Lag vagy töltés alatt kiesett ismétlések nem halmozódnak fel. Hiányzó cél várakozik. Felismert friss chathiba késlelteti a további próbát; a szöveg átírása ezt nem rövidíti.

A Küldés kérve csak a chat API hívását jelenti. Egyező saját chat echo esetén Szerver-visszajelzés megfigyelve jelenhet meg. Echo hiányára nem ismétel, és egyik állapot sem bizonyít minden olvasónak kézbesítést. A világból kilépés szünetelteti a futást a visszatérésig; logout/reload törli.
