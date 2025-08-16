--------------------------------------------------
--  Classificação do catálogo de obras físicas  --
--------------------------------------------------

/*
INSERT INTO kdd.processos (id_processo, titulo, descricao)
  VALUES (7, 'Classificação do Acervo Físico', 'Realiza a classificação de vários atributos no acervo físico')
  ON CONFLICT DO NOTHING;
*/
  
CREATE OR REPLACE PROCEDURE kdd.processo_kdd_07()
AS $$
DECLARE
  v_id_acervo integer := 1;
  v_id_processo integer := 7;
BEGIN
  -------------------------
  --  Pré-processamento  --
  -------------------------

  -- inicia o processo de KDD
  PERFORM kdd.util_iniciar_processo_kdd(v_id_processo);

  ------------
  RAISE NOTICE 'Atributo 1: palavras-chave';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 1, 'Palavra-chave', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 1, palavras_chave.id_palavra_chave, palavras_chave.palavra 
    FROM palavras_chave
    INNER JOIN objetos_palavras_chave ON palavras_chave.id_palavra_chave = objetos_palavras_chave.id_palavra_chave
    INNER JOIN objetos_fisicos ON objetos_palavras_chave.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_palavras_chave.id_objeto, 1, objetos_palavras_chave.id_palavra_chave 
    FROM objetos_palavras_chave INNER JOIN objetos_fisicos ON objetos_palavras_chave.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
  
  ------------
  RAISE NOTICE 'Atributo 2: categorias';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 2, 'Categoria', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 2, categorias.id_categoria, categorias.nome 
    FROM categorias
    INNER JOIN objetos_categorias ON categorias.id_categoria = objetos_categorias.id_categoria
    INNER JOIN objetos_fisicos ON objetos_categorias.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND categorias.id_categoria in (
      SELECT DISTINCT ltree2text(subpath(caminho, 1, 1))::integer
      FROM categorias WHERE id_acervo = v_id_acervo AND nlevel(caminho) >= 2
    );

  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT DISTINCT v_id_processo, objetos_categorias.id_objeto, 2, ltree2text(subpath(categorias.caminho, 1, 1))::integer
    FROM objetos_categorias 
    INNER JOIN objetos_fisicos ON objetos_categorias.id_objeto = objetos_fisicos.id_objeto
    INNER JOIN categorias ON categorias.id_categoria = objetos_categorias.id_categoria
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND nlevel(categorias.caminho) >= 2; 
	
  ------------
  RAISE NOTICE 'Atributo 3: formatos';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 3, 'Formato', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 3, formatos.id_formato, formatos.nome 
    FROM formatos
    INNER JOIN objetos ON formatos.id_formato = objetos.id_formato
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos.id_objeto, 3, objetos.id_formato
    FROM objetos INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    INNER JOIN formatos ON objetos.id_formato = formatos.id_formato
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  ------------
  RAISE NOTICE 'Atributo 4: autores';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 4, 'Autor', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 4, autores.id_autor, autores.nome 
    FROM autores
    INNER JOIN objetos_fisicos_autores ON autores.id_autor = objetos_fisicos_autores.id_autor
    INNER JOIN objetos_fisicos ON objetos_fisicos_autores.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos_autores.id_objeto, 4, autores.id_autor 
    FROM objetos_fisicos_autores
    INNER JOIN autores ON objetos_fisicos_autores.id_autor = autores.id_autor
    INNER JOIN objetos_fisicos ON objetos_fisicos_autores.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  ------------
  RAISE NOTICE 'Atributo 5: editoras';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 5, 'Editora', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 5, editoras.id_editora, editoras.nome 
    FROM editoras
    INNER JOIN objetos_fisicos ON editoras.id_editora = objetos_fisicos.id_editora
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos.id_objeto, 5, editoras.id_editora
    FROM objetos_fisicos INNER JOIN editoras ON objetos_fisicos.id_editora = editoras.id_editora
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  ------------
  /*RAISE NOTICE 'Atributo 6: fontes';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 6, 'Fonte', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 6, fontes.id_fonte, fontes.nome 
    FROM fontes
    INNER JOIN objetos_fisicos_fontes ON fontes.id_fonte = objetos_fisicos_fontes.id_fonte
	WHERE objetos_fisicos_fontes.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos_fontes.id_objeto, 6, fontes.id_fonte
    FROM objetos_fisicos_fontes INNER JOIN fontes ON objetos_fisicos_fontes.id_fonte = fontes.id_fonte
	WHERE objetos_fisicos_fontes.id_acervo = v_id_acervo;*/
	
  ------------
  RAISE NOTICE 'Atributo 7: doenças indicações';
  
  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 7, 'Doença', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 7, doencas.id_doenca, doencas.descricao 
    FROM doencas
    INNER JOIN objetos_indicacoes_medicas ON doencas.id_doenca = objetos_indicacoes_medicas.id_doenca
    INNER JOIN objetos_fisicos ON objetos_indicacoes_medicas.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_indicacoes_medicas.indicado = 0; 
   
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_indicacoes_medicas.id_objeto, 7, objetos_indicacoes_medicas.id_doenca 
    FROM objetos_indicacoes_medicas INNER JOIN objetos_fisicos
    ON objetos_indicacoes_medicas.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_indicacoes_medicas.indicado = 0;
	
  ------------
  /*RAISE NOTICE 'Atributo 8: idioma';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 8, 'Idioma', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 8, objetos.id_idioma, idiomas.nome || ' (' || idiomas.local || ')' AS nome
    FROM objetos
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    INNER JOIN idiomas ON objetos.id_idioma = idiomas.id_idioma
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.id_idioma IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, of.id_objeto, 8, o.id_idioma
    FROM objetos o
    INNER JOIN objetos_fisicos of ON o.id_objeto = of.id_objeto
    INNER JOIN idiomas i ON o.id_idioma = i.id_idioma
    WHERE of.id_acervo = v_id_acervo AND o.id_idioma IS NOT NULL;*/
	
  ------------
  RAISE NOTICE 'Atributo 9: ano de publicação';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 9, 'Ano', 'N');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 9, kdd.util_discretizar(objetos_fisicos.ano_publicacao, 10), 
      kdd.util_discretizar(objetos_fisicos.ano_publicacao, 10)
    FROM objetos_fisicos
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_fisicos.ano_publicacao IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos.id_objeto, 9, kdd.util_discretizar(objetos_fisicos.ano_publicacao, 10)
    FROM objetos_fisicos
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_fisicos.ano_publicacao IS NOT NULL; 
	
  ------------
  RAISE NOTICE 'Atributo 10: número de páginas';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 10, 'Páginas', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 10, kdd.util_discretizar(objetos_fisicos.numero_paginas, 20),
      kdd.util_discretizar(objetos_fisicos.numero_paginas, 20)
      || '-' || kdd.util_discretizar(objetos_fisicos.numero_paginas, 20) + 19 AS nome
    FROM objetos_fisicos
    INNER JOIN objetos ON objetos_fisicos.id_objeto = objetos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_fisicos.numero_paginas IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos.id_objeto, 10, kdd.util_discretizar(objetos_fisicos.numero_paginas, 20)
    FROM objetos_fisicos
    INNER JOIN objetos ON objetos_fisicos.id_objeto = objetos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos_fisicos.numero_paginas IS NOT NULL;
	
  ------------
  RAISE NOTICE 'Atributo 11: ilustradores';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 11, 'Ilustrador', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 11, ilustradores.id_ilustrador, ilustradores.nome 
    FROM ilustradores
    INNER JOIN objetos_fisicos_ilustradores ON ilustradores.id_ilustrador = objetos_fisicos_ilustradores.id_ilustrador
    INNER JOIN objetos_fisicos ON objetos_fisicos_ilustradores.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos_fisicos_ilustradores.id_objeto, 11, ilustradores.id_ilustrador
    FROM objetos_fisicos_ilustradores
    INNER JOIN ilustradores ON objetos_fisicos_ilustradores.id_ilustrador = ilustradores.id_ilustrador
    INNER JOIN objetos_fisicos ON objetos_fisicos_ilustradores.id_objeto = objetos_fisicos.id_objeto
	WHERE objetos_fisicos.id_acervo = v_id_acervo;
	
  ------------
  RAISE NOTICE 'Atributo 12: indicação escolar';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 12, 'Escolaridade', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 12, objetos.indicacao_escolaridade, 
      CASE objetos.indicacao_escolaridade
          WHEN 0 THEN 'educação infantil'
          WHEN 1 THEN '1° ano fundamental'
          WHEN 2 THEN '2° ano fundamental'
          WHEN 3 THEN '3° ano fundamental'
          WHEN 4 THEN '4° ano fundamental'
          WHEN 5 THEN '5° ano fundamental'
          WHEN 6 THEN '6° ano fundamental'
          WHEN 7 THEN '7° ano fundamental'
          WHEN 8 THEN '8° ano fundamental'
          WHEN 9 THEN '9° ano fundamental'
          WHEN 10 THEN '1° ano médio'
          WHEN 11 THEN '2° ano médio'
          WHEN 12 THEN '3° ano médio'
          WHEN 13 THEN 'ensino superior'
        END AS nome
    FROM objetos
	INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_escolaridade IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos.id_objeto, 12, objetos.indicacao_escolaridade
    FROM objetos
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_escolaridade IS NOT NULL; 
	
  ------------
  RAISE NOTICE 'Atributo 13: indicação de gênero';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 13, 'Gênero', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 13, objetos.indicacao_genero, 
      CASE objetos.indicacao_genero
        WHEN 0 THEN 'Feminino'
        WHEN 1 THEN 'Masculino'
        WHEN 2 THEN 'Ambos sexos'
      END AS nome
    FROM objetos
	INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_genero IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos.id_objeto, 13, objetos.indicacao_genero
    FROM objetos
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_genero IS NOT NULL;

  ------------
  RAISE NOTICE 'Atributo 14: indicação faixa etária inicial';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 14, 'Idade inicial', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 14, kdd.util_discretizar(objetos.indicacao_faixa_etaria_inicio, 3), 
      kdd.util_discretizar(objetos.indicacao_faixa_etaria_inicio, 3) 
      || '-' || kdd.util_discretizar(objetos.indicacao_faixa_etaria_inicio, 3) + 2
      || ' anos' AS nome
    FROM objetos
	INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_faixa_etaria_inicio IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos.id_objeto, 14, kdd.util_discretizar(objetos.indicacao_faixa_etaria_inicio, 3)
    FROM objetos
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_faixa_etaria_inicio IS NOT NULL;
	
  ------------
  RAISE NOTICE 'Atributo 15: indicação faixa etária final';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 15, 'Idade final', 'C');
  
  INSERT INTO kdd.itens (id_processo, id_atributo, id_item, nome) 
    SELECT DISTINCT v_id_processo, 15, kdd.util_discretizar(objetos.indicacao_faixa_etaria_fim, 3), 
      kdd.util_discretizar(objetos.indicacao_faixa_etaria_fim, 3) 
      || '-' || kdd.util_discretizar(objetos.indicacao_faixa_etaria_fim, 3) + 2
      || ' anos' AS nome
    FROM objetos
	INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_faixa_etaria_fim IS NOT NULL;
	
  INSERT INTO kdd.transacoes (id_processo, id_transacao, id_atributo, id_item) 
    SELECT v_id_processo, objetos.id_objeto, 15, kdd.util_discretizar(objetos.indicacao_faixa_etaria_fim, 3)
    FROM objetos
    INNER JOIN objetos_fisicos ON objetos.id_objeto = objetos_fisicos.id_objeto
    WHERE objetos_fisicos.id_acervo = v_id_acervo AND objetos.indicacao_faixa_etaria_fim IS NOT NULL; 

  ------------
  RAISE NOTICE 'Atributo 16: palavras do título';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 16, 'Título', 'C');

  INSERT INTO kdd.textos (id_processo, id_atributo, id_texto, texto)
    SELECT v_id_processo, 16, o.id_objeto, o.titulo || COALESCE(' ' || o.subtitulo, '')
    FROM objetos o INNER JOIN objetos_fisicos of ON o.id_objeto = of.id_objeto
	WHERE of.id_acervo = v_id_acervo AND o.titulo IS NOT NULL;

  PERFORM kdd.util_mineracao_texto(v_id_processo, 20, 0.1, 16);

  ------------
  RAISE NOTICE 'Atributo 17: palavras do resumo';

  INSERT INTO kdd.atributos (id_processo, id_atributo, nome, tipo) VALUES 
	(v_id_processo, 17, 'Resumo', 'C');

  INSERT INTO kdd.textos (id_processo, id_atributo, id_texto, texto)
    SELECT v_id_processo, 17, o.id_objeto, o.resumo 
    FROM objetos o INNER JOIN objetos_fisicos of ON o.id_objeto = of.id_objeto
	WHERE of.id_acervo = v_id_acervo AND o.resumo IS NOT NULL;

  PERFORM kdd.util_mineracao_texto(v_id_processo, 20, 0.1, 17);
  

  --------------------------
  --  Mineração de dados  --
  --------------------------

  -- O atributo de decisão é:
  --     Formato(3)
  -- Os atributos de classificação são:
  --     Páginas(10), Título(16)
  
  PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título'], 
	ARRAY['60-79', 'bent'],
	/* detalhado = */true);

  PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título', 'Título'], 
	ARRAY['60-79', 'chic', 'bent'],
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


CREATE OR REPLACE PROCEDURE kdd.processo_kdd_07_preprocessado()
AS $$
DECLARE
  v_id_processo integer := 7;
BEGIN
  --
  -- Classificar uma obra de acordo com a sua função.
  --
  -- O atributo de decisão é:
  --     Formato(3)
  -- Os atributos de classificação são:
  --     Páginas(10), Título(16)
  --

  PERFORM kdd.bayes(v_id_processo, 'Categoria', 
    ARRAY['Páginas', 'Título', 'Formato'], 
	ARRAY['60-79', 'bent', 'Quadrinho'],
	false);

  PERFORM kdd.bayes(v_id_processo, 'Categoria', 
    ARRAY['Páginas', 'Formato'], 
	ARRAY['60-79', 'Quadrinho'],
	false);

  PERFORM kdd.bayes(v_id_processo, 'Categoria', 
    ARRAY['Páginas', 'Formato', 'Título'], 
	ARRAY['20-39', 'Livro', 'matemát'],
	false);

  --
  -- Prever o formato de uma obra.
  --
  -- O atributo de decisão é:
  --     Formato(3)
  -- Os atributos de classificação são:
  --     Páginas(10), Título(16)
  --
  
  PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título'], 
	ARRAY['60-79', 'bent'],
	false);

  PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título', 'Título'], 
	ARRAY['60-79', 'chic', 'bent'],
	false);

  PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título'], 
	ARRAY['0-19', 'cinderel'],
	false);

   PERFORM kdd.bayes(v_id_processo, 'Formato', 
    ARRAY['Páginas', 'Título'], 
	ARRAY['20-39', 'cinderel'],
	false);
END;
$$ LANGUAGE plpgsql;


--------------------------------------------------------------
--  Inicia o processo de KDD e exibe as regras descobertas  --
--------------------------------------------------------------

DO $$
BEGIN
  -- CALL kdd.processo_kdd_07();
  CALL kdd.processo_kdd_07_preprocessado();
END $$;

