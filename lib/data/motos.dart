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
    required this.imagem,
    this.anoFabricacao = 2025,
    this.descricao = 'Motocicleta revisada, confortável e pronta para locação.',
    this.indicacao = 'Indicada para deslocamentos urbanos e uso diário.',
    this.destaque,
    this.disponivelParaAluguel = true,
    this.fotos = const [],
  });

  final String id;
  final String nome;
  final String categoria;
  final String cilindrada;
  final String cambio;
  final String consumo;
  final int precoDia;
  final String imagem;
  final int anoFabricacao;
  final String descricao;
  final String indicacao;
  final String? destaque;
  final bool disponivelParaAluguel;
  final List<Uint8List> fotos;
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
    cambio: 'Semi-automatico',
    consumo: '45 km/l',
    precoDia: 69,
    imagem: 'assets/images/Honda-biz125.jpg',
    anoFabricacao: 2024,
    descricao: 'Compacta e prática, com ótimo espaço para pequenas bagagens.',
    indicacao:
        'Indicada para quem busca economia e facilidade no trânsito urbano.',
    destaque: 'Mais economica',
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
    cambio: 'Automatico',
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
    cambio: 'Semi-automatico',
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
    cambio: 'Automatico',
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
    cambio: 'Automatico',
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
    cambio: 'Automatico',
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
];

String formatarPreco(num valor) {
  final inteiro = valor.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final remaining = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'R\$ ${buffer.toString()},00';
}
