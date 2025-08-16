------------------------------------------------------
--  Exemplo para o classificador bayesiano ingênuo  --
------------------------------------------------------

CREATE OR REPLACE PROCEDURE kdd.processo_kdd_05()
AS $$
DECLARE
  v_id_processo integer := 5;
BEGIN
  -------------------------
  --  Pré-processamento  --
  -------------------------

  -- inicia o processo de KDD
  PERFORM kdd.util_iniciar_processo_kdd(v_id_processo);

  -- cria o exemplo
  CREATE TEMPORARY TABLE bayes_exemplo (
	  id integer NOT NULL,
	  aparencia character varying(100) NOT NULL,
	  temperatura character varying(100) NOT NULL,
	  umidade character varying(100) NOT NULL,
	  vento character varying(100) NOT NULL,
	  jogar_tenis character varying(100) NOT NULL,
	  CONSTRAINT pk_bayes_exemplo PRIMARY KEY (id)
  );

  INSERT INTO bayes_exemplo VALUES 
	( 1, 'Ensolarado', 'Quente',   'Alta',   'Fraco', 'Não'),
	( 2, 'Ensolarado', 'Quente',   'Alta',   'Forte', 'Não'),
	( 3, 'Nublado',    'Quente',   'Alta',   'Fraco', 'Sim'),
	( 4, 'Chuvoso',    'Moderado', 'Alta',   'Fraco', 'Sim'),
	( 5, 'Chuvoso',    'Fresco',   'Normal', 'Fraco', 'Sim'),
	( 6, 'Chuvoso',    'Fresco',   'Normal', 'Forte', 'Não'),
	( 7, 'Nublado',    'Fresco',   'Normal', 'Forte', 'Sim'),
	( 8, 'Ensolarado', 'Moderado', 'Alta',   'Fraco', 'Não'),
	( 9, 'Ensolarado', 'Fresco',   'Normal', 'Fraco', 'Sim'),
	(10, 'Chuvoso',    'Moderado', 'Normal', 'Fraco', 'Sim'),
	(11, 'Ensolarado', 'Moderado', 'Normal', 'Forte', 'Sim'),
	(12, 'Nublado',    'Moderado', 'Alta',   'Forte', 'Sim'),
	(13, 'Nublado',    'Quente',   'Normal', 'Fraco', 'Sim'),
	(14, 'Chuvoso',    'Moderado', 'Alta',   'Forte', 'Não');

  -- insera este registro para verificar que o algoritmo
  -- se adapta e aprende com novos registros inseridos.
  
  INSERT INTO bayes_exemplo VALUES 
	(15, 'Ensolarado', 'Quente',   'Alta',   'Fraco', 'Não');

  -- transforma os registros para o formato basket
  -- cada decisão de jogar tênis é mapeado como uma transação
  
  ------------
  RAISE NOTICE 'Atributo 0: jogar_tenis';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo)
    VALUES (v_id_processo, 0, 'jogar_tenis', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome)
	SELECT DISTINCT v_id_processo, 0, kdd.util_hash_text(jogar_tenis), jogar_tenis
    FROM bayes_exemplo;
  
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item)
    SELECT v_id_processo, id, 0, kdd.util_hash_text(jogar_tenis)
    FROM bayes_exemplo;

  ------------
  RAISE NOTICE 'Atributo 1: aparencia';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo)
    VALUES (v_id_processo, 1, 'aparencia', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome)
	SELECT DISTINCT v_id_processo, 1, kdd.util_hash_text(aparencia), aparencia
    FROM bayes_exemplo;
  
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item)
    SELECT v_id_processo, id, 1, kdd.util_hash_text(aparencia)
    FROM bayes_exemplo;
  
  ------------
  RAISE NOTICE 'Atributo 2: temperatura';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo)
    VALUES (v_id_processo, 2, 'temperatura', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome)
	SELECT DISTINCT v_id_processo, 2, kdd.util_hash_text(temperatura), temperatura
    FROM bayes_exemplo;
  
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item)
    SELECT v_id_processo, id, 2, kdd.util_hash_text(temperatura)
    FROM bayes_exemplo;

  ------------
  RAISE NOTICE 'Atributo 3: umidade';
  
  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo)
    VALUES (v_id_processo, 3, 'umidade', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome)
	SELECT DISTINCT v_id_processo, 3, kdd.util_hash_text(umidade), umidade
    FROM bayes_exemplo;
  
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item)
    SELECT v_id_processo, id, 3, kdd.util_hash_text(umidade)
    FROM bayes_exemplo;

  ------------
  RAISE NOTICE 'Atributo 4: vento';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo)
    VALUES (v_id_processo, 4, 'vento', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome)
	SELECT DISTINCT v_id_processo, 4, kdd.util_hash_text(vento), vento
    FROM bayes_exemplo;
  
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item)
    SELECT v_id_processo, id, 4, kdd.util_hash_text(vento)
    FROM bayes_exemplo;

  -- deleta a tabela de exemplo
  DROP TABLE bayes_exemplo;

  
  --------------------------
  --  Mineração de dados  --
  --------------------------
  
  -- O atributo de decisão é:
  --     jogar_tenis(0)
  -- Os atributos de classificação são:
  --     aparência(1), temperatura(2), umidade(3) e vento(4)
  
  PERFORM kdd.bayes(v_id_processo, 'jogar_tenis', 
    ARRAY['aparencia', 'temperatura', 'umidade', 'vento'], 
	ARRAY['Ensolarado', 'Quente', 'Alta', 'Fraco'],
	/* detalhado = */true);


  -------------------------
  --  Pós-processamento  --
  -------------------------
  
  -- inicia o pós-processamento
  PERFORM kdd.util_iniciar_pos_processamento();

  -- finaliza o processo de KDD
  PERFORM kdd.util_finalizar_processo_kdd(v_id_processo);
  
END;
$$ LANGUAGE plpgsql;


--------------------------------
--  Inicia o processo de KDD  --
--------------------------------

DO $$
BEGIN
  CALL kdd.processo_kdd_05();
END $$;

/*
SELECT * 
FROM kdd.atributos
WHERE id_processo = 5
ORDER BY id_atributo;

SELECT * 
FROM kdd.itens
WHERE id_processo = 5
ORDER BY id_atributo, id_item;

SELECT id_transacao, id_atributo, id_item
FROM kdd.transacoes
WHERE id_processo = 5
ORDER BY id_transacao, id_atributo, id_item;
*/
