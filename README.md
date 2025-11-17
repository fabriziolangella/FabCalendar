# FabCalendar
🗓️ FabCalendar: Il Tuo Calendario Personalizzato
FabCalendar è un'applicazione iOS sviluppata in SwiftUI che implementa una vista calendario mensile custom, focalizzata su un'estetica moderna e una logica di rendering del giorno ottimizzata per la piattaforma.

🛠️ Dettagli Tecnici e Implementazione

L'intera UI è costruita in SwiftUI (compatibilità iOS 18.0+) e sfrutta diverse tecniche avanzate:

1. Architettura della Vista Principale

ContentView gestisce la logica principale e il rendering.

Gestione dello Stato: Lo stato del mese visualizzato è gestito tramite la proprietà @State private var displayedMonth = Date(), permettendo aggiornamenti reattivi dell'UI.

GeometryReader e Layout Custom: L'intera vista è avvolta in un GeometryReader per calcolare dinamicamente le metriche di layout. La funzione layoutInfo(for size: CGSize) determina la dimensione ideale della cella (cellSize) e l'altezza totale della griglia (gridHeight), garantendo che la griglia sia centrata e coerente indipendentemente dalle dimensioni dello schermo.

2. Logica del Calendario

generateDays(for date: Date): Questa funzione è il cuore della logica di visualizzazione. Utilizza Calendar.current per determinare:

Il primo giorno del mese e il numero totale di giorni.

Offset Iniziale: Calcola il numero di giorni vuoti iniziali (leadingEmpty) per allineare correttamente il primo giorno del mese con il giorno della settimana corretto, rispettando la calendar.firstWeekday.

Padding Finale: Aggiunge i giorni vuoti finali (trailingEmpty) per completare l'ultima riga, assicurando che la griglia sia sempre un multiplo di 7.

Struttura Dati: I dati per il rendering sono incapsulati nella private struct **CalendarDay**, che contiene la Date? (opzionale per le celle vuote), la label (numero del giorno), e lo stato isToday.

3. Componenti UI (Views)

customNavigationTitle: Utilizza .ultraThinMaterial per creare un effetto frosted glass (vetro smerigliato). Combina LinearGradient per un colore di testo sfumato e un bordo stroke con un gradiente per un look tridimensionale.

dayGrid(layout:): Impiega una LazyVGrid con GridItem(.flexible(), spacing: daySpacing) ripetuto 7 volte. L'uso di LazyVGrid ottimizza il caricamento delle celle.

Stilizzazione Condizionale:

dayBackground(for day:) e textColor(for day:) applicano stili dinamici in base a calendar.isDateInToday(date) e calendar.isDateInWeekend(date), offrendo un feedback visivo immediato (es. evidenziazione di Oggi con un rosso più intenso e ombreggiatura più marcata).

4. Accessibilità

dayCell: Le celle vuote (day.date == nil) sono contrassegnate come .accessibilityHidden(true).

Le celle attive forniscono un'etichetta di accessibilità completa (accessibilityLabel) formattata come data completa (f.dateStyle = .full), migliorando l'esperienza per gli utenti che utilizzano VoiceOver.

🎨 Design System e Stile

Tema: Predominantemente scuro, con un focus su tonalità rosse/bordeaux intense (es. Color(red: 0.9, green: 0.2, blue: 0.2)).

Gradienti: Utilizzo estensivo di LinearGradient per lo sfondo (backgroundGradient) e gli elementi in primo piano (titolo) per conferire profondità e un effetto "vibrante".

👨‍💻 Autore

Sviluppato da Fabrizio Langella.
