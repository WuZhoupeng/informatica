-- =========================================================
-- CREAZIONE TABELLE
-- =========================================================

CREATE TABLE IF NOT EXISTS MITTENTE (
    Denominaz1  VARCHAR(60)  NOT NULL,
    Denominaz2  VARCHAR(60)  NOT NULL,
    Telefono    VARCHAR(20),
    FAX         VARCHAR(20),
    Obsoleto    BOOLEAN      NOT NULL,
    Cod_fisc    VARCHAR(16),
    Titolo      VARCHAR(20),
    Tramite     VARCHAR(40),
    Part_IVA    CHAR(11),
    Tipo        VARCHAR(30)  NOT NULL,
    Via         VARCHAR(80)  NOT NULL,
    Citta       VARCHAR(50)  NOT NULL,
    CAP         CHAR(5)      NOT NULL,
    PRIMARY KEY (Denominaz1, Denominaz2)
);

CREATE TABLE IF NOT EXISTS RIPARTO (
    Codice       VARCHAR(10)   NOT NULL,
    Significato  VARCHAR(100)  NOT NULL,
    PRIMARY KEY (Codice)
);

CREATE TABLE IF NOT EXISTS CARICO (
    Numero         INTEGER       NOT NULL,
    Anno           INTEGER       NOT NULL,
    Tipo           VARCHAR(30),
    Numero_atto    VARCHAR(20),
    Data_atto      DATE,
    Oggetto        VARCHAR(200)  NOT NULL,
    Data           DATE          NOT NULL,
    FK_Denominaz1  VARCHAR(60)   NOT NULL,
    FK_Denominaz2  VARCHAR(60)   NOT NULL,
    FK_Codice      VARCHAR(10)   NOT NULL,
    PRIMARY KEY (Numero, Anno),
    FOREIGN KEY (FK_Denominaz1, FK_Denominaz2)
        REFERENCES MITTENTE (Denominaz1, Denominaz2),
    FOREIGN KEY (FK_Codice)
        REFERENCES RIPARTO (Codice)
);

CREATE TABLE IF NOT EXISTS SCARICO (
    Numero         INTEGER       NOT NULL,
    Anno           INTEGER       NOT NULL,
    Data           DATE          NOT NULL,
    Tipo           VARCHAR(30),
    Annotazioni    VARCHAR(200),
    Oggetto        VARCHAR(200)  NOT NULL,
    FK_Denominaz1  VARCHAR(60)   NOT NULL,
    FK_Denominaz2  VARCHAR(60)   NOT NULL,
    FK_Numero_C    INTEGER,
    FK_Anno_C      INTEGER,
    FK_Codice      VARCHAR(10)   NOT NULL,
    PRIMARY KEY (Numero, Anno),
    FOREIGN KEY (FK_Denominaz1, FK_Denominaz2)
        REFERENCES MITTENTE (Denominaz1, Denominaz2),
    FOREIGN KEY (FK_Numero_C, FK_Anno_C)
        REFERENCES CARICO (Numero, Anno),
    FOREIGN KEY (FK_Codice)
        REFERENCES RIPARTO (Codice),
    CHECK ((FK_Numero_C IS NULL AND FK_Anno_C IS NULL)
        OR (FK_Numero_C IS NOT NULL AND FK_Anno_C IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS S_ESTERNO (
    Nome_prim     VARCHAR(60)  NOT NULL,
    Nome_sec      VARCHAR(60)  NOT NULL,
    Obsoleto      BOOLEAN      NOT NULL,
    Indirizzo     VARCHAR(120) NOT NULL,
    Num_telefono  VARCHAR(20),
    Num_FAX       VARCHAR(20),
    PRIMARY KEY (Nome_prim, Nome_sec)
);

CREATE TABLE IF NOT EXISTS DIPENDENTE (
    Nome      VARCHAR(40)  NOT NULL,
    Cognome   VARCHAR(40)  NOT NULL,
    Ufficio   VARCHAR(50)  NOT NULL,
    Autorizz  VARCHAR(20)  NOT NULL,
    Obsoleto  BOOLEAN      NOT NULL,
    PRIMARY KEY (Nome, Cognome)
);

CREATE TABLE IF NOT EXISTS AFFIDAM_EST (
    Data_inizio_aff  DATE         NOT NULL,
    Data_fine_aff    DATE         NOT NULL,
    FK_Anno_C        INTEGER      NOT NULL,
    FK_Numero_C      INTEGER      NOT NULL,
    FK_Nome_prim     VARCHAR(60)  NOT NULL,
    FK_Nome_sec      VARCHAR(60)  NOT NULL,
    PRIMARY KEY (FK_Anno_C, FK_Numero_C, FK_Nome_prim, FK_Nome_sec),
    FOREIGN KEY (FK_Numero_C, FK_Anno_C)
        REFERENCES CARICO (Numero, Anno),
    FOREIGN KEY (FK_Nome_prim, FK_Nome_sec)
        REFERENCES S_ESTERNO (Nome_prim, Nome_sec),
    CHECK (Data_fine_aff >= Data_inizio_aff)
);

CREATE TABLE IF NOT EXISTS AFFIDAM_INT (
    Data_inizio_aff  DATE         NOT NULL,
    Data_fine_aff    DATE         NOT NULL,
    FK_Anno_C        INTEGER      NOT NULL,
    FK_Numero_C      INTEGER      NOT NULL,
    FK_Nome          VARCHAR(40)  NOT NULL,
    FK_Cognome       VARCHAR(40)  NOT NULL,
    PRIMARY KEY (FK_Anno_C, FK_Numero_C, FK_Nome, FK_Cognome),
    FOREIGN KEY (FK_Numero_C, FK_Anno_C)
        REFERENCES CARICO (Numero, Anno),
    FOREIGN KEY (FK_Nome, FK_Cognome)
        REFERENCES DIPENDENTE (Nome, Cognome),
    CHECK (Data_fine_aff >= Data_inizio_aff)
);

CREATE TABLE IF NOT EXISTS OPERAZIONE (
    Data_operaz  DATE         NOT NULL,
    Ora_operaz   TIME         NOT NULL,
    FK_Nome      VARCHAR(40)  NOT NULL,
    FK_Cognome   VARCHAR(40)  NOT NULL,
    Tipo_operaz  VARCHAR(30)  NOT NULL,
    PRIMARY KEY (Data_operaz, Ora_operaz, FK_Nome, FK_Cognome),
    FOREIGN KEY (FK_Nome, FK_Cognome)
        REFERENCES DIPENDENTE (Nome, Cognome)
);

-- =========================================================
-- POPOLAMENTO
-- =========================================================

INSERT INTO MITTENTE
    (Denominaz1, Denominaz2, Telefono, FAX, Obsoleto, Cod_fisc, Titolo, Tramite, Part_IVA, Tipo, Via, Citta, CAP)
VALUES
    ('Comune di Borgoverde', 'Ufficio Tecnico', '0100000001', '0100000002', FALSE, '00000000001', NULL, 'PEC', NULL, 'Ente pubblico', 'Piazza Roma 1', 'Borgoverde', '00001'),
    ('Edil Aurora', 'S.r.l.', '0200000001', NULL, FALSE, '00000000002', NULL, 'Posta', '00000000002', 'Azienda', 'Via Milano 24', 'Pratolungo', '00002'),
    ('Rossi', 'Mario', NULL, NULL, FALSE, NULL, 'Ing.', 'A mano', NULL, 'Privato', 'Via Verdi 7', 'Collefiorito', '00003'),
    ('Studio Bianchi', 'Associati', '0300000001', '0300000002', TRUE, NULL, 'Avv.', NULL, '00000000004', 'Studio legale', 'Corso Italia 50', 'Borgoverde', '00001');

INSERT INTO RIPARTO
    (Codice, Significato)
VALUES
    ('AMM', 'Affari amministrativi'),
    ('TEC', 'Ufficio tecnico e lavori'),
    ('LEG', 'Affari legali'),
    ('CON', 'Contabilita e bilancio');

INSERT INTO CARICO
    (Numero, Anno, Tipo, Numero_atto, Data_atto, Oggetto, Data, FK_Denominaz1, FK_Denominaz2, FK_Codice)
VALUES
    (1, 2026, 'Lettera', 'PROT-118', '2026-01-08', 'Richiesta documentazione cantiere', '2026-01-12', 'Comune di Borgoverde', 'Ufficio Tecnico', 'TEC'),
    (2, 2026, 'Fattura', 'FT-45', '2026-02-02', 'Fattura lavori di manutenzione', '2026-02-05', 'Edil Aurora', 'S.r.l.', 'CON'),
    (3, 2026, NULL, NULL, NULL, 'Istanza di accesso agli atti', '2026-03-10', 'Rossi', 'Mario', 'AMM'),
    (4, 2026, 'Diffida', 'D-7', '2026-04-01', 'Diffida per ritardo nei pagamenti', '2026-04-03', 'Studio Bianchi', 'Associati', 'LEG');

INSERT INTO SCARICO
    (Numero, Anno, Data, Tipo, Annotazioni, Oggetto, FK_Denominaz1, FK_Denominaz2, FK_Numero_C, FK_Anno_C, FK_Codice)
VALUES
    (1, 2026, '2026-01-20', 'Lettera', NULL, 'Invio documentazione cantiere', 'Comune di Borgoverde', 'Ufficio Tecnico', 1, 2026, 'TEC'),
    (2, 2026, '2026-03-25', 'PEC', 'Allegate copie richieste', 'Risposta a istanza di accesso', 'Rossi', 'Mario', 3, 2026, 'AMM'),
    (3, 2026, '2026-04-18', 'Raccomandata', 'Con ricevuta di ritorno', 'Riscontro alla diffida', 'Studio Bianchi', 'Associati', 4, 2026, 'LEG'),
    (4, 2026, '2026-05-06', NULL, NULL, 'Comunicazione chiusura estiva', 'Edil Aurora', 'S.r.l.', NULL, NULL, 'AMM');

INSERT INTO S_ESTERNO
    (Nome_prim, Nome_sec, Obsoleto, Indirizzo, Num_telefono, Num_FAX)
VALUES
    ('Studio Tecnico', 'Ferri', FALSE, 'Via Dante 3, Borgoverde', '0400000001', '0400000002'),
    ('Consulenze', 'Galli', FALSE, 'Via Leopardi 15, Pratolungo', '0500000001', NULL),
    ('Avvocato', 'Conti', FALSE, 'Corso Garibaldi 8, Collefiorito', NULL, NULL),
    ('Archivi', 'Riuniti', TRUE, 'Viale Europa 100, Borgoverde', '0600000001', NULL);

INSERT INTO DIPENDENTE
    (Nome, Cognome, Ufficio, Autorizz, Obsoleto)
VALUES
    ('Laura', 'Neri', 'Protocollo', 'Amministratore', FALSE),
    ('Paolo', 'Greco', 'Tecnico', 'Scrittura', FALSE),
    ('Giulia', 'Fontana', 'Legale', 'Scrittura', FALSE),
    ('Marco', 'Riva', 'Ragioneria', 'Lettura', TRUE);

INSERT INTO AFFIDAM_EST
    (Data_inizio_aff, Data_fine_aff, FK_Anno_C, FK_Numero_C, FK_Nome_prim, FK_Nome_sec)
VALUES
    ('2026-01-13', '2026-01-19', 2026, 1, 'Studio Tecnico', 'Ferri'),
    ('2026-02-06', '2026-02-20', 2026, 2, 'Consulenze', 'Galli'),
    ('2026-04-04', '2026-04-17', 2026, 4, 'Avvocato', 'Conti');

INSERT INTO AFFIDAM_INT
    (Data_inizio_aff, Data_fine_aff, FK_Anno_C, FK_Numero_C, FK_Nome, FK_Cognome)
VALUES
    ('2026-01-12', '2026-01-20', 2026, 1, 'Paolo', 'Greco'),
    ('2026-02-05', '2026-02-27', 2026, 2, 'Marco', 'Riva'),
    ('2026-03-11', '2026-03-25', 2026, 3, 'Laura', 'Neri'),
    ('2026-04-03', '2026-04-18', 2026, 4, 'Giulia', 'Fontana');

INSERT INTO OPERAZIONE
    (Data_operaz, Ora_operaz, FK_Nome, FK_Cognome, Tipo_operaz)
VALUES
    ('2026-01-12', '09:15:00', 'Laura', 'Neri', 'Inserimento'),
    ('2026-01-20', '11:40:00', 'Paolo', 'Greco', 'Inserimento'),
    ('2026-03-25', '16:05:00', 'Laura', 'Neri', 'Modifica'),
    ('2026-04-18', '10:30:00', 'Giulia', 'Fontana', 'Inserimento');

