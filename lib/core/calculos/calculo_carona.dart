// Motor central de cálculo de caronas do UniDrive.
//
// Toda carona criada pelo aplicativo passa por calcularCaronaUniDrive.
// A função é pura: recebe apenas números e devolve o detalhamento do custo,
// facilitando testes e reutilização em qualquer tela (oferecer carona,
// sugestão de preço, histórico etc.).

/// Detalhamento do custo de uma carona.
class ResultadoCalculoCarona {
  const ResultadoCalculoCarona({
    required this.distanciaKm,
    required this.custoCombustivel,
    required this.custoDesgaste,
    required this.custoTotal,
    required this.valorPorPessoa,
    this.litrosConsumidos = 0,
    this.valorMinimoSugerido = 0,
  });

  final double distanciaKm;
  final double custoCombustivel;
  final double custoDesgaste;
  final double custoTotal;
  final double valorPorPessoa;

  /// Combustível consumido na viagem, em litros.
  final double litrosConsumidos;

  /// Menor valor que pode ser cobrado por passageiro.
  final double valorMinimoSugerido;

  /// Alias curto para o valor mínimo sugerido.
  double get valorMinimo => valorMinimoSugerido;
}

/// Custo de desgaste por quilômetro rodado.
const double custoDesgastePorKm = 0.20;

/// Preço de referência da gasolina usado quando não há um valor informado.
/// TODO(API): buscar a cotação atual do combustível do backend.
const double precoCombustivelPadraoUniDrive = 5.80;

/// Calcula o custo de uma carona e o valor por passageiro.
///
/// Exemplo: 20 km, gasolina a R$ 5,80, consumo de 10 km/L e 2 ocupantes
/// resultam em R$ 11,60 de combustível, R$ 4,00 de desgaste, R$ 15,60 no
/// total e R$ 7,80 por pessoa.
ResultadoCalculoCarona calcularCaronaUniDrive({
  required double distanciaKm,
  required double precoCombustivel,
  required double consumoKmLitro,
  required int ocupantes,
}) {
  // Guardas contra entradas inválidas (evita Infinity/NaN na interface).
  final distancia = distanciaKm < 0 ? 0.0 : distanciaKm;
  final preco = precoCombustivel < 0 ? 0.0 : precoCombustivel;
  final consumo = consumoKmLitro <= 0 ? 0.0 : consumoKmLitro;

  final litrosConsumidos = consumo > 0 ? distancia / consumo : 0.0;
  final custoCombustivel = litrosConsumidos * preco;
  final custoDesgaste = distancia * custoDesgastePorKm;
  final custoTotal = custoCombustivel + custoDesgaste;
  final valorPorPessoa = ocupantes > 0 ? custoTotal / ocupantes : custoTotal;

  return ResultadoCalculoCarona(
    distanciaKm: distancia,
    custoCombustivel: custoCombustivel,
    custoDesgaste: custoDesgaste,
    custoTotal: custoTotal,
    valorPorPessoa: valorPorPessoa,
    litrosConsumidos: litrosConsumidos,
    valorMinimoSugerido: valorPorPessoa,
  );
}
