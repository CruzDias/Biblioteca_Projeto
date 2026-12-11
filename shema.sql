CREATE DATABASE IF NOT EXISTS biblioteca;
USE biblioteca;

CREATE TABLE IF NOT EXISTS pessoas(
    id INT AUTO_INCREMENT PRIMARY KEY,
    tipo ENUM('bibliotecario', 'leitor') NOT NULL,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    foto VARCHAR(255),
    interesses TEXT  -- só usado por Leitor
);

CREATE TABLE IF NOT EXISTS autores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(150) NOT NULL UNIQUE,
    data_nascimento DATE,
    data_falecimento DATE

);

CREATE TABLE IF NOT EXISTS livros (
    id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    titulo VARCHAR(200) NOT NULL,
    sinopse TEXT,
    genero VARCHAR(50) NOT NULL,
    idioma VARCHAR(50) NOT NULL,
);

CREATE TABLE IF NOT EXISTS autores_livros (
    autor_id INT NOT NULL,
    livro_id INT NOT NULL,
    PRIMARY KEY (autor_id, livro_id),
    FOREIGN KEY (autor_id) REFERENCES autores(id),
    FOREIGN KEY (livro_id) REFERENCES livros(id)
);

CREATE TABLE exemplares(
    id INT AUTO_INCREMENT PRIMARY KEY,
    livro_id INT NOT NULL,
    estado ENUM('disponiveis', ' emprestado', 'reservadp', 'danificado') NOT NULL DEFAULT 'disponivel',
    FOREIGN KEY (livro_id) REFERENCES livros(id)
);

CREATE TABLE emprestimos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    leitor_id INT NOT NULL,
    data_emprestimo DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (leitor_id) REFERENCES pessoas(id)
);

CREATE TABLE linhas_emprestimo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    emprestimo_id INT NOT NULL,
    exemplar_id INT NOT NULL,
    data_prevista_devolucao DATE NOT NULL,
    data_devolucao DATE,
    status ENUM('ativo', 'devolvido', 'em_atraso') NOT NULL DEFAULT 'ativo',
    FOREIGN KEY (emprestimo_id) REFERENCES emprestimos(id),
    FOREIGN KEY (exemplar_id) REFERENCES exemplares(id)
);

CREATE TABLE multas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    linha_emprestimo_id INT NOT NULL,
    bibliotecario_id INT,
    valor DECIMAL(6,2),  -- derivado no modelo, mas guardado por conveniência
    data_emissao DATE NOT NULL DEFAULT (CURRENT_DATE),
    estado ENUM('pendente', 'paga', 'cancelada') NOT NULL DEFAULT 'pendente',
    data_pagamento DATE,
    FOREIGN KEY (linha_emprestimo_id) REFERENCES linhas_emprestimo(id),
    FOREIGN KEY (bibliotecario_id) REFERENCES pessoas(id)
);

CREATE TABLE reservas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    leitor_id INT NOT NULL,
    livro_id INT NOT NULL,
    data_requisito DATE NOT NULL DEFAULT (CURRENT_DATE),
    estado ENUM('pendente', 'confirmada', 'cancelada', 'expirada') NOT NULL DEFAULT 'pendente',
    FOREIGN KEY (leitor_id) REFERENCES pessoas(id),
    FOREIGN KEY (livro_id) REFERENCES livros(id)
);

CREATE TABLE avaliacoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    leitor_id INT NOT NULL,
    livro_id INT NOT NULL,
    estrelas TINYINT NOT NULL CHECK (estrelas BETWEEN 1 AND 5),
    comentario TEXT,
    data DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (leitor_id) REFERENCES pessoas(id),
    FOREIGN KEY (livro_id) REFERENCES livros(id)
);

CREATE TABLE denuncias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    leitor_id INT NOT NULL,
    avaliacao_id INT NOT NULL,
    bibliotecario_id INT,
    motivo TEXT NOT NULL,
    data_denuncia DATE NOT NULL DEFAULT (CURRENT_DATE),
    estado ENUM('aberta', 'em_analise', 'resolvida', 'rejeitada') NOT NULL DEFAULT 'aberta',
    data_solucao DATE,
    FOREIGN KEY (leitor_id) REFERENCES pessoas(id),
    FOREIGN KEY (avaliacao_id) REFERENCES avaliacoes(id),
    FOREIGN KEY (bibliotecario_id) REFERENCES pessoas(id)
);





--PT50 0007 0236 0029 7760 0025 3
--carolina rodrigues 