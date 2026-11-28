import 'dart:typed_data';

class Moto {
  const Moto({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.cilindrada,
    required this.cambio,
    required this.consumo,
    required this.precoDia,
    this.marca = '',
    this.precoSemanal = 0,
    this.precoMensal = 0,
    required this.imagem,
    this.anoFabricacao = 2025,
    this.sincronizadaBanco = false,
    this.descricao = 'Motocicleta revisada, confortável e pronta para locação.',
    this.indicacao = 'Indicada para deslocamentos urbanos e uso diário.',
    this.destaque,
    this.disponivelParaAluguel = true,
    this.quantidadeTotal,
    this.quantidadeDisponivel,
    this.quantidadeReservada,
    this.quantidadeLocada,
    this.quantidadeManutencao,
    this.fotos = const [],
  });

  final String id;
  final String nome;
  final String categoria;
  final String cilindrada;
  final String cambio;
  final String consumo;
  final num precoDia;
  final String marca;
  final int precoSemanal;
  final int precoMensal;
  final String imagem;
  final int anoFabricacao;
  final bool sincronizadaBanco;
  final String descricao;
  final String indicacao;
  final String? destaque;
  final bool disponivelParaAluguel;
  final int? quantidadeTotal;
  final int? quantidadeDisponivel;
  final int? quantidadeReservada;
  final int? quantidadeLocada;
  final int? quantidadeManutencao;
  final List<Uint8List> fotos;

  int get valorSemanal =>
      precoSemanal > 0 ? precoSemanal : (precoDia * 7 * 0.9).round();

  int get valorMensal =>
      precoMensal > 0 ? precoMensal : (precoDia * 30 * 0.75).round();
}

class ComposicaoPlanoLocacao {
  const ComposicaoPlanoLocacao({
    required this.meses,
    required this.semanas,
    required this.diarias,
  });

  factory ComposicaoPlanoLocacao.deDias(int dias) {
    if (dias < 1) {
      throw ArgumentError.value(
        dias,
        'dias',
        'Deve haver ao menos uma diária.',
      );
    }

    final meses = dias ~/ 30;
    final diasRestantes = dias % 30;
    final semanas = diasRestantes ~/ 7;
    return ComposicaoPlanoLocacao(
      meses: meses,
      semanas: semanas,
      diarias: diasRestantes % 7,
    );
  }

  final int meses;
  final int semanas;
  final int diarias;

  String get descricao {
    final itens = [
      if (meses > 0) meses == 1 ? '1 plano mensal' : '$meses planos mensais',
      if (semanas > 0)
        semanas == 1 ? '1 plano semanal' : '$semanas planos semanais',
      if (diarias > 0) '$diarias diária${diarias == 1 ? '' : 's'}',
    ];
    return itens.join(' + ');
  }

  num calcularTotal(Moto moto) =>
      meses * moto.valorMensal +
      semanas * moto.valorSemanal +
      diarias * moto.precoDia;
}

const motos = [
  Moto(
    id: 'cg-160',
    nome: 'Honda CG 160 Start',
    categoria: 'Urbana',
    cilindrada: '160cc',
    cambio: 'Manual',
    consumo: '38 km/l',
    precoDia: 79,
    imagem: 'assets/images/cg160.jpg',
    anoFabricacao: 2025,
    descricao:
        'Moto leve, econômica e ágil para os deslocamentos do dia a dia.',
    indicacao: 'Ideal para cidade, trabalho e trajetos com bastante movimento.',
    destaque: 'Mais alugada',
  ),
  Moto(
    id: 'biz-125',
    nome: 'Honda Biz 125',
    categoria: 'Urbana',
    cilindrada: '125cc',
    cambio: 'Semiautomático',
    consumo: '45 km/l',
    precoDia: 69,
    imagem: 'assets/images/Honda-biz125.jpg',
    anoFabricacao: 2024,
    descricao: 'Compacta e prática, com ótimo espaço para pequenas bagagens.',
    indicacao:
        'Indicada para quem busca economia e facilidade no trânsito urbano.',
    destaque: 'Mais econômica',
  ),
  Moto(
    id: 'fazer-250',
    nome: 'Yamaha Fazer 250',
    categoria: 'Esportiva',
    cilindrada: '250cc',
    cambio: 'Manual',
    consumo: '30 km/l',
    precoDia: 129,
    imagem: 'assets/images/fazer-fz25-abs.jpg',
    anoFabricacao: 2025,
    descricao:
        'Naked esportiva com bom desempenho e posição de pilotagem confortável.',
    indicacao: 'Recomendada para cidade e viagens curtas com mais desempenho.',
  ),
  Moto(
    id: 'pcx-160',
    nome: 'Honda PCX 160',
    categoria: 'Scooter',
    cilindrada: '160cc',
    cambio: 'Automático',
    consumo: '40 km/l',
    precoDia: 149,
    imagem: 'assets/images/moto-pcx160.jpg',
    anoFabricacao: 2025,
    descricao: 'Scooter moderna, confortável e fácil de pilotar no trânsito.',
    indicacao: 'Ideal para deslocamentos urbanos confortáveis e econômicos.',
    destaque: 'Conforto',
  ),
  Moto(
    id: 'lander-250',
    nome: 'XRE 19 ABS',
    categoria: 'Trail',
    cilindrada: '250cc',
    cambio: 'Manual',
    consumo: '28 km/l',
    precoDia: 159,
    imagem: 'assets/images/XRE-190-ABS.jpg',
    anoFabricacao: 2024,
    descricao: 'Trail versátil para encarar asfalto e estradas com segurança.',
    indicacao:
        'Indicada para quem alterna entre cidade, rodovia e vias irregulares.',
  ),
  Moto(
    id: 'sahara-500',
    nome: 'Honda XRE 300 Sahara',
    categoria: 'Trail',
    cilindrada: '300cc',
    cambio: 'Manual',
    consumo: '26 km/l',
    precoDia: 189,
    imagem: 'assets/images/Honda XRE 300 Sahara.jpg',
    anoFabricacao: 2025,
    descricao: 'Trail de maior cilindrada, com conforto para percursos longos.',
    indicacao: 'Recomendada para aventura, viagens e estradas variadas.',
    destaque: 'Aventura',
  ),
  Moto(
    id: 'pop-110i',
    nome: 'Honda Pop 110i',
    categoria: 'Urbana',
    cilindrada: '110cc',
    cambio: 'Semiautomático',
    consumo: '50 km/l',
    precoDia: 59,
    imagem: 'assets/images/pop110.jpg',
    anoFabricacao: 2024,
    descricao: 'Modelo simples, econômico e de manutenção acessível.',
    indicacao:
        'Ideal para trajetos urbanos curtos e para quem prioriza baixo custo.',
    destaque: 'Baixo custo',
  ),
  Moto(
    id: 'cg-160-2021',
    nome: 'CG 160 Start 2021',
    categoria: 'Urbana',
    cilindrada: '162,7cc',
    cambio: 'Manual',
    consumo: '42 km/l',
    precoDia: 89,
    imagem: 'assets/images/CG-160-Start-2021.jpg',
    anoFabricacao: 2021,
    descricao: 'Moto urbana confiável, com manutenção prática e bom consumo.',
    indicacao: 'Indicada para uso diário na cidade e deslocamentos econômicos.',
  ),
  Moto(
    id: 'elite-125',
    nome: 'Honda Elite 125',
    categoria: 'Scooter',
    cilindrada: '125cc',
    cambio: 'Automático',
    consumo: '43 km/l',
    precoDia: 160,
    imagem: 'assets/images/Honda-biz125.jpg',
    anoFabricacao: 2024,
    descricao:
        'Scooter compacta com pilotagem simples e excelente praticidade.',
    indicacao: 'Recomendada para cidade, compras e deslocamentos rápidos.',
  ),
  Moto(
    id: 'nmax-160',
    nome: 'Yamaha NMAX 160',
    categoria: 'Scooter',
    cilindrada: '160cc',
    cambio: 'Automático',
    consumo: '38 km/l',
    precoDia: 199,
    imagem: 'assets/images/moto-pcx160.jpg',
    anoFabricacao: 2025,
    descricao: 'Scooter premium com conforto, tecnologia e bom desempenho.',
    indicacao: 'Ideal para quem quer conforto superior no uso urbano.',
    destaque: 'Premium',
  ),
  Moto(
    id: 'cb650r',
    nome: 'Honda CB650R',
    categoria: 'Esportiva',
    cilindrada: '650cc',
    cambio: 'Manual',
    consumo: '28 km/l',
    precoDia: 179,
    imagem: 'assets/images/honda-cb650r.jpg',
    anoFabricacao: 2024,
    descricao: 'Naked de alta cilindrada com motor forte e visual marcante.',
    indicacao: 'Indicada para pilotos experientes e viagens com desempenho.',
  ),
  Moto(
    id: 'xmax-300',
    nome: 'Yamaha XMAX 300',
    categoria: 'Scooter',
    cilindrada: '292cc',
    cambio: 'Automático',
    consumo: '30 km/l',
    precoDia: 250,
    imagem: 'assets/images/Yamaha-XMAX-300.jpg',
    anoFabricacao: 2025,
    descricao:
        'Maxi-scooter espaçosa e confortável para percursos mais longos.',
    indicacao: 'Recomendada para viagens e deslocamentos com mais bagagem.',
    destaque: 'Viagem',
  ),
  Moto(
    id: 'mt-03',
    nome: 'Yamaha MT-03',
    categoria: 'Esportiva',
    cilindrada: '321cc',
    cambio: 'Manual',
    consumo: '24 km/l',
    precoDia: 219,
    imagem: 'assets/images/moto-fazer250.jpg',
    anoFabricacao: 2024,
    descricao:
        'Esportiva equilibrada, com boa resposta e posição de pilotagem firme.',
    indicacao: 'Ideal para cidade e rodovia, com diversão e controle.',
  ),
  Moto(
    id: 'cb-600f',
    nome: 'Honda CB 600 F Hornet',
    categoria: 'Esportiva',
    cilindrada: '600cc',
    cambio: 'Manual',
    consumo: '22 km/l',
    precoDia: 299,
    imagem: 'assets/images/Honda-CB-600-F-Hornet.jpg',
    anoFabricacao: 2023,
    descricao:
        'Esportiva de alta cilindrada para quem procura potência e emoção.',
    indicacao:
        'Indicada para pilotos experientes e viagens de maior distância.',
    destaque: 'Alta cilindrada',
  ),
  Moto(
    id: 'xr-300',
    nome: 'Honda XR 300',
    categoria: 'Trail',
    cilindrada: '289cc',
    cambio: 'Manual',
    consumo: '30 km/l',
    precoDia: 199,
    imagem: 'assets/images/XRE-190-ABS.jpg',
    anoFabricacao: 2023,
    descricao:
        'Dual-sport robusta, com suspensão longa e boa estabilidade fora de estrada.',
    indicacao:
        'Recomendada para estradas de terra, trilhas leves e aventuras de fim de semana.',
  ),
  Moto(
    id: 'cb-500x',
    nome: 'Honda CB 500X',
    categoria: 'Trail',
    cilindrada: '471cc',
    cambio: 'Manual',
    consumo: '21 km/l',
    precoDia: 249,
    imagem: 'assets/images/Honda XRE 300 Sahara.jpg',
    anoFabricacao: 2023,
    descricao:
        'Trail esportiva com motor bicilíndrico e posição confortável para viagens.',
    indicacao:
        'Indicada para viagens longas e trajetos mistos entre asfalto e estrada.',
  ),
  Moto(
    id: 'cb-300r',
    nome: 'Honda CB 300R',
    categoria: 'Esportiva',
    cilindrada: '293cc',
    cambio: 'Manual',
    consumo: '27 km/l',
    precoDia: 189,
    imagem: 'assets/images/honda-cb650r.jpg',
    anoFabricacao: 2025,
    descricao:
        'Naked compacta com visual moderno e pilotagem ágil no trânsito.',
    indicacao:
        'Ideal para quem quer desempenho a mais sem abrir mão da prática.',
  ),
  Moto(
    id: 'xsr-155',
    nome: 'Yamaha XSR 155',
    categoria: 'Esportiva',
    cilindrada: '155cc',
    cambio: 'Manual',
    consumo: '38 km/l',
    precoDia: 109,
    imagem: 'assets/images/fazer-fz25-abs.jpg',
    anoFabricacao: 2024,
    descricao:
        'Neo-retro leve e divertida, com centro de gravidade baixo e ótimo giro.',
    indicacao:
        'Indicada para iniciantes que querem estilo e desempenho na cidade.',
  ),
  Moto(
    id: 'mt-07',
    nome: 'Yamaha MT-07',
    categoria: 'Esportiva',
    cilindrada: '689cc',
    cambio: 'Manual',
    consumo: '22 km/l',
    precoDia: 279,
    imagem: 'assets/images/moto-fazer250.jpg',
    anoFabricacao: 2024,
    descricao: 'Naked bicilíndrica com torque generoso e pilotagem viciante.',
    indicacao:
        'Recomendada para pilotos experientes, cidade e rodovia com diversão.',
  ),
  Moto(
    id: 'ninja-400',
    nome: 'Kawasaki Ninja 400',
    categoria: 'Esportiva',
    cilindrada: '399cc',
    cambio: 'Manual',
    consumo: '26 km/l',
    precoDia: 239,
    imagem: 'assets/images/Honda-CB-600-F-Hornet.jpg',
    anoFabricacao: 2025,
    descricao:
        'Esportiva de entrada com motor bicilíndrico, leve e bem equilibrada.',
    indicacao:
        'Indicada para quem quer uma moto esportiva de verdade, cidade e pista leve.',
  ),
  Moto(
    id: 'z400',
    nome: 'Kawasaki Z400',
    categoria: 'Esportiva',
    cilindrada: '399cc',
    cambio: 'Manual',
    consumo: '27 km/l',
    precoDia: 229,
    imagem: 'assets/images/honda-cb650r.jpg',
    anoFabricacao: 2025,
    descricao:
        'Naked esportiva com ergonomia confortável e resposta pronta do motor.',
    indicacao: 'Ideal para o dia a dia com cara de esportiva e bom desempenho.',
  ),
  Moto(
    id: 'lead-125',
    nome: 'Honda LEAD 125',
    categoria: 'Scooter',
    cilindrada: '125cc',
    cambio: 'Automático',
    consumo: '43 km/l',
    precoDia: 99,
    imagem: 'assets/images/moto-pcx160.jpg',
    anoFabricacao: 2024,
    descricao:
        'Scooter espaçosa, com baú amplo e excelente custo por quilômetro.',
    indicacao:
        'Perfeita para entregas, compras e deslocamentos urbanos práticos.',
  ),
  Moto(
    id: 'freego-125',
    nome: 'Yamaha FreeGo 125',
    categoria: 'Scooter',
    cilindrada: '125cc',
    cambio: 'Semiautomático',
    consumo: '44 km/l',
    precoDia: 89,
    imagem: 'assets/images/moto-pcx160.jpg',
    anoFabricacao: 2024,
    descricao:
        'Scooter econômica com corte de motor e boa agilidade no trânsito.',
    indicacao: 'Ideal para trajetos urbanos curtos e uso urbano intenso.',
  ),
  Moto(
    id: 'liberty-150',
    nome: 'Piaggio Liberty 150',
    categoria: 'Scooter',
    cilindrada: '150cc',
    cambio: 'Automático',
    consumo: '38 km/l',
    precoDia: 119,
    imagem: 'assets/images/Yamaha-XMAX-300.jpg',
    anoFabricacao: 2024,
    descricao: 'Scooter europeia com acabamento caprichado e pilotagem leve.',
    indicacao: 'Recomendada para quem valoriza design e conforto na cidade.',
  ),
  Moto(
    id: 'enkyn-125',
    nome: 'Suzuki ENKYN 125',
    categoria: 'Urbana',
    cilindrada: '125cc',
    cambio: 'Manual',
    consumo: '43 km/l',
    precoDia: 69,
    imagem: 'assets/images/moto-cg160.jpg',
    anoFabricacao: 2024,
    descricao:
        'Moto urbana simples e resistente, com manutenção barata e fácil.',
    indicacao: 'Indicada para o dia a dia econômico e para primeiro condutor.',
  ),
  Moto(
    id: 'bmw-c-400-gt',
    nome: 'BMW C 400 GT',
    categoria: 'Scooter',
    cilindrada: '350cc',
    cambio: 'Automático',
    consumo: '26 km/l',
    precoDia: 329,
    imagem: 'assets/images/Yamaha-XMAX-300.jpg',
    anoFabricacao: 2024,
    descricao:
        'Maxi-scooter premium com conforto de carro, freios ABS e acabamento BMW.',
    indicacao:
        'Recomendada para viagens longas e deslocamentos executivos com todo conforto.',
    destaque: 'Maxi-scooter',
  ),
];

String formatarPreco(num valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final remaining = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
  }
  return 'R\$ ${buffer.toString()},${partes[1]}';
}
