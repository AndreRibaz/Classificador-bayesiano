---------------------------------------
--  Classificador Bayesiano Ingênuo  --
---------------------------------------

CREATE OR REPLACE FUNCTION kdd.bayes(p_id_processo integer, p_atributo_decisao character varying, 
  p_atributos_classificacao character varying[], p_nomes_classificacao character varying[],
  detalhado boolean = false)
  RETURNS void AS $$
DECLARE 
  id_atributo_decisao integer;
  nome_decisao character varying[];
  id_item_decisao integer[];
  n_item_decisao integer;
  n_decisoes integer;

  id_atributo_classificacao integer[];
  nome_classificacao character varying[];
  id_item_classificacao integer;
  n_item_classificacao integer;
  
  p numeric;
  pr numeric;
  i integer;
  j integer;
  temporario integer;

  prob_decisao_final numeric;
  nome_decisao_final character varying;
BEGIN
  -- interface
  RAISE NOTICE '';
  RAISE NOTICE 'CLASSIFICADOR BAYESIANO INGÊNUO';
  RAISE NOTICE '-------------------------------';
  RAISE NOTICE '';

  -- inicializa variáveis de decisão
  prob_decisao_final := 0;
  nome_decisao_final := NULL;

  -- recupera o id_atributo do atributo de decisão (id_atributo = 0)
  SELECT id_atributo INTO id_atributo_decisao
    FROM kdd.atributos
	WHERE id_processo = p_id_processo AND LOWER(nome) = LOWER(p_atributo_decisao);
  
  -- recupera os nomes do atributo de decisão (id_atributo = 0), ex. sim ou não
  nome_decisao := ARRAY(
    SELECT LOWER(nome) 
	  FROM kdd.itens 
      WHERE id_processo = p_id_processo AND id_atributo = id_atributo_decisao
	  ORDER BY nome
  );
  id_item_decisao := ARRAY(
    SELECT id_item
	  FROM kdd.itens 
      WHERE id_processo = p_id_processo AND id_atributo = id_atributo_decisao
	  ORDER BY nome
  );
  
  IF detalhado THEN
    RAISE NOTICE 'Nomes de decisão = %', nome_decisao;
    RAISE NOTICE 'Itens de decisão = %', id_item_decisao;
  END IF;

  -- inicializa as variáveis de classificação
  FOR i IN 1..array_length(p_atributos_classificacao, 1) LOOP

    -- recupera o id_atributo do atributo de classificação
	SELECT id_atributo INTO temporario
      FROM kdd.atributos
	  WHERE id_processo = p_id_processo AND LOWER(nome) = LOWER(p_atributos_classificacao[i]);
	id_atributo_classificacao[i] := temporario;

    -- normaliza os nomes de classificação minúsculo
	nome_classificacao[i] := LOWER(p_nomes_classificacao[i]);
	
  END LOOP;
  
  -- calcula o número de transações
  SELECT COUNT(*) INTO n_decisoes 
    FROM kdd.transacoes 
	WHERE id_processo = p_id_processo AND id_atributo = id_atributo_decisao;

  -- verifica se existem transações
  IF n_decisoes = 0 THEN
	RAISE NOTICE 'Nenhuma decisão pôde ser tomada.';
	RETURN;
  ELSIF detalhado THEN
    RAISE NOTICE '';
  END IF;

  -- avalia a probabilidade de cada item de decisão
  FOR i IN 1 .. array_length(id_item_decisao, 1) LOOP

	-- probabilidade
	SELECT COUNT(*) INTO n_item_decisao
	  FROM kdd.transacoes 
	  WHERE id_processo = p_id_processo AND id_atributo = id_atributo_decisao 
	  AND id_item = id_item_decisao[i];
	  
	p := n_item_decisao / n_decisoes::double precision;

	IF detalhado THEN
	  RAISE NOTICE 'P(%) = % / % = %', nome_decisao[i], n_item_decisao, 
	    n_decisoes, kdd.util_formatar_numero(p, 6);
	END IF;

	-- verifica denominador
	IF n_item_decisao = 0 THEN
	  CONTINUE;
	END IF;

	-- inicializa fórmula de bayes
	pr := p;

	-- avalia a probabilidade de cada item de classificação condicionado ao item de decisão
	FOR j IN 1 .. array_length(nome_classificacao, 1) LOOP

		-- recupera itens de classificação
	    SELECT id_item INTO id_item_classificacao
		  FROM kdd.itens 
	      WHERE id_processo = p_id_processo AND id_atributo = id_atributo_classificacao[j] 
		  AND LOWER(nome) = nome_classificacao[j];
	
		-- probabilidade condicionada
		SELECT COUNT(*) INTO n_item_classificacao
		  FROM (
			SELECT id_transacao
			  FROM kdd.transacoes
			  WHERE id_processo = p_id_processo AND id_atributo = id_atributo_classificacao[j] 
			  AND id_item = id_item_classificacao
			INTERSECT
			SELECT id_transacao
			  FROM kdd.transacoes 
			  WHERE id_processo = p_id_processo AND id_atributo = id_atributo_decisao 
			  AND id_item = id_item_decisao[i]
		  ) AS a;
		  
		p := n_item_classificacao / n_item_decisao::double precision;

		IF detalhado THEN
		  RAISE NOTICE 'P(% | %) = % / % = %', nome_classificacao[j], nome_decisao[i], 
		    n_item_classificacao, n_item_decisao, kdd.util_formatar_numero(p, 6);
		END IF;

		-- calcula fórmula de bayes ingênuo
		pr := pr * p;

	END LOOP;

	-- imprimi a fórmula de bayes
	IF detalhado THEN
	  RAISE NOTICE 'Pr{%} = %', nome_decisao[i], kdd.util_formatar_numero(pr, 6);
	  RAISE NOTICE '';
	END IF;

	-- seleciona a melhor decisão até agora
	IF prob_decisao_final < pr THEN
	  prob_decisao_final := pr;
	  nome_decisao_final := nome_decisao[i];
	END IF;

  END LOOP;

  -- exibe decisão final
  IF nome_decisao_final IS NOT NULL THEN
    RAISE NOTICE 'Decisão final para % é % com probabilidade %.', 
	  nome_classificacao, UPPER(nome_decisao_final), kdd.util_formatar_numero(prob_decisao_final, 6);
  ELSE
    RAISE NOTICE 'Nenhuma decisão pôde ser tomada.';
  END IF;
  
END;
$$ LANGUAGE plpgsql;

