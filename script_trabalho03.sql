/*
TRABALHO PRÁTICO 03 - OPERADORES E FUNÇÕES SQL
Aluno: João Gabriel Vilela Figueiredo
RA: 007571
Tema: Sistema de Gerenciamento de Oficina Mecânica

Este script dá continuidade ao banco de dados desenvolvido no Trabalho 01.
Ele utiliza as tabelas cliente, veiculo, funcionario, servico,
ordem_servico e item_ordem_servico.

IMPORTANTE:
Execute este arquivo no banco de dados do projeto da oficina mecânica,
depois de executar o script de criação das tabelas (Trabalho 01).

As atualizações iniciais garantem que as consultas de período recente e
verificação de NULL retornem registros válidos.
*/

-- COMPLEMENTO DOS DADOS PARA GARANTIR O RETORNO DAS CONSULTAS.
UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 5
WHERE id_ordem = 1;

UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 10
WHERE id_ordem = 2;

UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 15
WHERE id_ordem = 3;

UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 3,
    observacao = NULL
WHERE id_ordem = 4;

UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 20
WHERE id_ordem = 5;

UPDATE ordem_servico
SET data_abertura = CURRENT_DATE - 25
WHERE id_ordem = 6;


-- QUESTÃO 1 - PRECEDÊNCIA LÓGICA COM PARÊNTESES (AND, OR).
-- Mostra ordens concluídas ou em andamento abertas nos últimos 30 dias.
-- Os parênteses garantem que o filtro de data seja aplicado aos dois status.
-- Sem os parênteses, o AND seria avaliado primeiro e ordens concluídas
-- poderiam aparecer mesmo fora do período de 30 dias.
SELECT
    id_ordem,
    data_abertura,
    status
FROM ordem_servico
WHERE (status = 'Concluida' OR status = 'Em andamento')
  AND data_abertura >= CURRENT_DATE - 30
ORDER BY data_abertura DESC;


-- QUESTÃO 2 - NEGAÇÃO E VERIFICAÇÃO DE NULOS (NOT, IS NULL).
-- Localiza ordens que não foram canceladas e ainda não possuem observação.
-- Isso ajuda a oficina a identificar atendimentos que precisam de informações.
SELECT
    id_ordem,
    status,
    observacao
FROM ordem_servico
WHERE NOT (status = 'Cancelada')
  AND observacao IS NULL;


-- QUESTÃO 3 - INTERVALOS INCLUSIVOS E LISTAS (BETWEEN, IN).
-- Lista serviços com valor entre R$ 100,00 e R$ 400,00
-- que pertencem a ordens abertas, em andamento ou concluídas.
SELECT
    s.descricao AS servico,
    s.valor_base AS valor_servico,
    os.status AS status_ordem
FROM servico s
INNER JOIN item_ordem_servico ios
    ON ios.id_servico = s.id_servico
INNER JOIN ordem_servico os
    ON os.id_ordem = ios.id_ordem
WHERE s.valor_base BETWEEN 100.00 AND 400.00
  AND os.status IN ('Aberta', 'Em andamento', 'Concluida')
ORDER BY s.valor_base;


-- QUESTÃO 4A - BUSCA TEXTUAL SEM DIFERENCIAR MAIÚSCULAS (ILIKE, %).
-- Procura serviços que tenham a palavra "troca" em qualquer parte da descrição.
SELECT
    id_servico,
    descricao,
    valor_base
FROM servico
WHERE descricao ILIKE '%troca%'
ORDER BY descricao;


-- QUESTÃO 4B - BUSCA COM CARACTERE ÚNICO (_).
-- Procura placas cujo padrão tenha três caracteres iniciais
-- seguidos por "1D23", demonstrando o uso do curinga de posição única.
SELECT
    id_veiculo,
    placa,
    marca,
    modelo
FROM veiculo
WHERE placa LIKE '___1D23';


-- QUESTÃO 5 - CÁLCULO PERCENTUAL E ARREDONDAMENTOS (ROUND, TRUNC).
-- Simula um reajuste de 7,5% nos valores dos serviços.
-- ROUND arredonda para duas casas e TRUNC apenas corta as casas excedentes.
SELECT
    descricao AS servico,
    valor_base AS valor_original,
    ROUND(valor_base * 1.075, 2) AS valor_com_reajuste_round,
    TRUNC(valor_base * 1.075, 2) AS valor_com_reajuste_trunc
FROM servico
ORDER BY descricao;


-- QUESTÃO 6A - CLASSIFICAÇÃO COM MÓDULO (MOD).
-- Classifica os serviços conforme o código seja par ou ímpar.
SELECT
    id_servico,
    descricao,
    CASE
        WHEN MOD(id_servico, 2) = 0 THEN 'Par'
        ELSE 'Impar'
    END AS classificacao_codigo
FROM servico
ORDER BY id_servico;


-- QUESTÃO 6B - SORTEIO DE UM FUNCIONÁRIO ATIVO (RANDOM).
-- Sorteia um funcionário ativo para uma possível distribuição de atendimento.
SELECT
    id_funcionario,
    nome,
    cargo
FROM funcionario
WHERE ativo = TRUE
ORDER BY RANDOM()
LIMIT 1;


-- QUESTÃO 7 - CONCATENAÇÃO, PADRONIZAÇÃO E EXTRAÇÃO DE TEXTO.
-- Monta uma identificação do cliente protegendo o e-mail contra NULL,
-- padroniza o nome com INITCAP e extrai o primeiro nome com SPLIT_PART.
SELECT
    CONCAT(
        'Cliente: ',
        c.nome,
        ' | E-mail: ',
        COALESCE(c.email, 'Nao informado')
    ) AS identificacao_cliente,
    INITCAP(c.nome) AS nome_padronizado,
    SPLIT_PART(c.nome, ' ', 1) AS primeiro_nome
FROM cliente c
ORDER BY c.id_cliente;


-- QUESTÃO 8 - EXTRAÇÃO TEMPORAL E PERÍODO (EXTRACT, DATE_TRUNC, INTERVAL).
-- Exibe ano, mês, dia da semana e início do dia das ordens abertas
-- nos últimos 30 dias.
SELECT
    id_ordem,
    data_abertura,
    EXTRACT(YEAR FROM data_abertura) AS ano_abertura,
    EXTRACT(MONTH FROM data_abertura) AS mes_abertura,
    EXTRACT(DOW FROM data_abertura) AS dia_semana,
    DATE_TRUNC('day', data_abertura) AS inicio_do_dia
FROM ordem_servico
WHERE data_abertura >= NOW() - INTERVAL '30 days'
ORDER BY data_abertura DESC;


-- QUESTÃO 9 - TEMPO DECORRIDO E PROJEÇÃO FUTURA (AGE, NOW, INTERVAL).
-- Calcula há quanto tempo cada ordem foi aberta e projeta uma data
-- 30 dias após a abertura, que pode ser usada como referência de acompanhamento.
SELECT
    id_ordem,
    data_abertura,
    AGE(NOW(), data_abertura) AS tempo_desde_abertura,
    (data_abertura + INTERVAL '30 days')::DATE AS data_projetada
FROM ordem_servico
ORDER BY data_abertura DESC;


-- QUESTÃO 10 - RELATÓRIO GERENCIAL FORMATADO (INNER JOIN, TO_CHAR, LPAD).
-- Gera um relatório com dados do cliente, veículo, funcionário e total da ordem.
-- A data é exibida no padrão brasileiro, o valor é formatado como moeda
-- e o código da ordem recebe zeros à esquerda.
SELECT
    LPAD(os.id_ordem::TEXT, 5, '0') AS codigo_ordem,
    c.nome AS cliente,
    CONCAT(v.marca, ' ', v.modelo) AS veiculo,
    f.nome AS funcionario_responsavel,
    TO_CHAR(os.data_abertura, 'DD/MM/YYYY') AS data_abertura,
    os.status,
    TO_CHAR(
        SUM(ios.quantidade * ios.valor_unitario),
        'FM"R$ "999G990D00'
    ) AS valor_total_formatado
FROM ordem_servico os
INNER JOIN veiculo v
    ON v.id_veiculo = os.id_veiculo
INNER JOIN cliente c
    ON c.id_cliente = v.id_cliente
INNER JOIN funcionario f
    ON f.id_funcionario = os.id_funcionario
INNER JOIN item_ordem_servico ios
    ON ios.id_ordem = os.id_ordem
GROUP BY
    os.id_ordem,
    c.nome,
    v.marca,
    v.modelo,
    f.nome,
    os.data_abertura,
    os.status
ORDER BY os.id_ordem;
