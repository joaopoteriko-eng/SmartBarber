/// <reference types="cypress"/>

const api = (rota) => `/index.php?url=api/${rota}`
const senha = '123456'
const auth = (token) => ({ Authorization: `Bearer ${token}` })

const loginComo = (email) =>
  cy.request({ method: 'POST', url: api('login'), body: { email, senha }, log: false })
    .then((resposta) => resposta.body.access_token)

// gera um CPF válido aleatório (para o cadastro não repetir a cada execução)
function gerarCpf() {
  const n = Array.from({ length: 9 }, () => Math.floor(Math.random() * 10))
  const dv = (base) => {
    const soma = base.reduce((acc, d, i) => acc + d * (base.length + 1 - i), 0)
    const r = (soma * 10) % 11
    return r === 10 ? 0 : r
  }
  const d1 = dv(n)
  const d2 = dv([...n, d1])
  return [...n, d1, d2].join('')
}

describe('autenticação e cadastro', () => {
  it('login válido 200', () => {
    cy.request('POST', api('login'), { email: 'dono@senai.com', senha }).then((resposta) => {
      expect(resposta.status).to.eq(200)
      expect(resposta.body.access_token).to.be.a('string')
      expect(resposta.body.token_type).to.eq('Bearer')
      expect(resposta.body.usuario.perfil).to.eq('dono')
    })
  })

  it('rejeitar senha errada 401', () => {
    cy.request({
      method: 'POST',
      url: api('login'),
      body: { email: 'dono@senai.com', senha: 'errada' },
      failOnStatusCode: false,
    }).then((resposta) => {
      expect(resposta.status).to.eq(401)
      expect(resposta.body.error.code).to.eq('invalid_credentials')
    })
  })

  it('cadastrar cliente 201 e rejeitar repetido 409', () => {
    const cliente = {
      nome: 'Cliente Cypress',
      email: `cypress${Date.now()}@teste.com`,
      cpf: gerarCpf(),
      senha,
    }
    cy.request('POST', api('cadastro'), cliente).then((resposta) => {
      expect(resposta.status).to.eq(201)
      expect(resposta.body.data.id).to.be.a('number')
    })
    cy.request({ method: 'POST', url: api('cadastro'), body: cliente, failOnStatusCode: false }).then((resposta) => {
      expect(resposta.status).to.eq(409)
      expect(resposta.body.error.code).to.eq('conflict')
    })
  })

  it('rejeitar cadastro com CPF inválido 422', () => {
    cy.request({
      method: 'POST',
      url: api('cadastro'),
      body: { nome: 'Teste', email: `inv${Date.now()}@teste.com`, cpf: '11111111111', senha },
      failOnStatusCode: false,
    }).then((resposta) => {
      expect(resposta.status).to.eq(422)
      expect(resposta.body.error.code).to.eq('validation_error')
      expect(JSON.stringify(resposta.body.error)).to.include('cpf')
    })
  })
})

describe('serviços (dono)', () => {
  let accessToken
  let servicoId

  beforeEach(() => {
    loginComo('dono@senai.com').then((token) => {
      accessToken = token
    })
  })

  it('consulta 200', () => {
    cy.request({ method: 'GET', url: api('servicos'), headers: auth(accessToken) }).then((resposta) => {
      expect(resposta.status).to.eq(200)
      expect(resposta.body.data).to.be.an('array')
      expect(resposta.body.count).to.eq(resposta.body.data.length)
    })
  })

  it('cadastrar serviço 201', () => {
    cy.request({
      method: 'POST',
      url: api('servicos'),
      headers: auth(accessToken),
      body: { descricao: 'Barba ' + Date.now(), preco_base: 35, duracao_min: 30 },
    }).then((resposta) => {
      expect(resposta.status).to.eq(201)
      expect(resposta.body.data.id).to.be.a('number')
      expect(resposta.headers.location).to.include(String(resposta.body.data.id))

      servicoId = resposta.body.data.id
    })
  })

  it('consultar serviço 200', () => {
    cy.request({ method: 'GET', url: api(`servicos&id=${servicoId}`), headers: auth(accessToken) }).then((resposta) => {
      expect(resposta.status).to.eq(200)
      expect(resposta.body.data.id).to.eq(servicoId)
      expect(resposta.body.data.preco_base).to.eq(35)
    })
  })

  it('alterar serviço 200', () => {
    const alteracao = { descricao: 'Barba premium', preco_base: 45, duracao_min: 40 }
    cy.request({
      method: 'PUT',
      url: api(`servicos&id=${servicoId}`),
      headers: auth(accessToken),
      body: alteracao,
    }).then((resposta) => {
      expect(resposta.status).to.eq(200)
      expect(resposta.body.data).to.include(alteracao)
    })
  })

  it('excluir serviço cadastrado 204', () => {
    cy.request({ method: 'DELETE', url: api(`servicos&id=${servicoId}`), headers: auth(accessToken) }).then((resposta) => {
      expect(resposta.status).to.eq(204)
      expect(resposta.body).to.be.empty
    })
  })

  it('confirmar serviço nao existe 404', () => {
    cy.request({
      method: 'GET',
      url: api(`servicos&id=${servicoId}`),
      headers: auth(accessToken),
      failOnStatusCode: false,
    }).then((resposta) => {
      expect(resposta.status).to.eq(404)
      expect(resposta.body.error.code).to.eq('not_found')
    })
  })

  it('rejeitar consulta sem token 401', () => {
    cy.request({ method: 'GET', url: api('servicos'), failOnStatusCode: false }).then((resposta) => {
      expect(resposta.status).to.eq(401)
      expect(resposta.body.error.code).to.eq('unauthorized')
    })
  })

  it('rejeitar serviço com preço inválido 422', () => {
    cy.request({
      method: 'POST',
      url: api('servicos'),
      headers: auth(accessToken),
      body: { descricao: 'Teste', preco_base: -5 },
      failOnStatusCode: false,
    }).then((resposta) => {
      expect(resposta.status).to.eq(422)
      expect(resposta.body.error.code).to.eq('validation_error')
      expect(JSON.stringify(resposta.body.error)).to.include('preco_base')
    })
  })
})

describe('agendamento (cliente)', () => {
  let accessToken

  beforeEach(() => {
    loginComo('neymar@senai.com').then((token) => {
      accessToken = token
    })
  })

  it('cliente não acessa serviços do dono 403', () => {
    cy.request({ method: 'GET', url: api('servicos'), headers: auth(accessToken), failOnStatusCode: false }).then((resposta) => {
      expect(resposta.status).to.eq(403)
      expect(resposta.body.error.code).to.eq('forbidden')
    })
  })

  it('listar barbearias 200 (público)', () => {
    cy.request(api('barbearias')).then((resposta) => {
      expect(resposta.status).to.eq(200)
      expect(resposta.body.data).to.be.an('array')
      expect(resposta.body.count).to.eq(resposta.body.data.length)
    })
  })

  it('fluxo: ver horários, agendar 201, repetir 409 e cancelar 204', () => {
    const d = new Date()
    d.setDate(d.getDate() + 3)
    const data = d.toISOString().slice(0, 10)
    const ids = {}

    cy.request(api('barbearias')).then(({ body }) => {
      const b = body.data.find((x) => x.nome_fantasia === 'Barbearia do Senai')
      expect(b, 'barbearia do seed').to.exist
      ids.barbearia = b.id
    })

    cy.then(() => cy.request(api(`catalogo&barbearia=${ids.barbearia}`))).then(({ body }) => {
      expect(body.data.servicos.length).to.be.greaterThan(0)
      expect(body.data.barbeiros.length).to.be.greaterThan(0)
      ids.servico = body.data.servicos[0].id
      ids.barbeiro = body.data.barbeiros[0].id
    })

    cy.then(() =>
      cy.request({
        url: api(`horarios&barbearia=${ids.barbearia}&servico=${ids.servico}&barbeiro=${ids.barbeiro}&data=${data}`),
        headers: auth(accessToken),
      })
    ).then(({ body }) => {
      expect(body.data.length).to.be.greaterThan(0)
      expect(body.count).to.eq(body.data.length)
      ids.dataHora = body.data[0].data_hora
    })

    const pedido = () => ({
      method: 'POST',
      url: api('agendamentos'),
      headers: auth(accessToken),
      body: { barbearia: ids.barbearia, servico: ids.servico, barbeiro: ids.barbeiro, data_hora: ids.dataHora },
      failOnStatusCode: false,
    })

    cy.then(() => cy.request(pedido())).then((resposta) => {
      expect(resposta.status).to.eq(201)
    })

    cy.then(() => cy.request(pedido())).then((resposta) => {
      expect(resposta.status).to.eq(409)
      expect(resposta.body.error.code).to.eq('conflict')
    })

    cy.request({ url: api('agendamentos'), headers: auth(accessToken) }).then(({ body }) => {
      const ag = body.data.find((a) => a.data_hora_marcada === ids.dataHora && a.status === 'agendado')
      expect(ag, 'agendamento criado').to.exist
      ids.agendamento = ag.id_agendamento
    })

    cy.then(() =>
      cy.request({ method: 'DELETE', url: api(`agendamentos&id=${ids.agendamento}`), headers: auth(accessToken) })
    ).then((resposta) => {
      expect(resposta.status).to.eq(204)
    })
  })

  it('rejeitar agendamentos sem token 401', () => {
    cy.request({ url: api('agendamentos'), failOnStatusCode: false }).then((resposta) => {
      expect(resposta.status).to.eq(401)
    })
  })
})