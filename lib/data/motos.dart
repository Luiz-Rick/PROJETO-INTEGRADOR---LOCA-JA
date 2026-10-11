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
    this.destaque,
    this.precoVenda,
    this.disponivelParaAluguel = true,
    this.disponivelParaVenda = false,
  });

  final String id;
  final String nome;
  final String categoria;
  final String cilindrada;
  final String cambio;
  final String consumo;
  final int precoDia;
  final String imagem;
  final String? destaque;
  final int? precoVenda;
  final bool disponivelParaAluguel;
  final bool disponivelParaVenda;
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
  ),
  Moto(
    id: 'Sahara',
    nome: 'Honda XRE 300 Sahara',
    categoria: 'Trail',
    cilindrada: '300cc',
    cambio: 'Manual',
    consumo: '26 km/l',
    precoDia: 189,
    imagem: 'assets/images/Honda XRE 300 Sahara.jpg',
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
    destaque: 'Baixo custo',
  ),
  Moto(
    id: 'CG 160',
    nome: 'CG 160 Start 2021',
    categoria: 'Urbana',
    cilindrada: '162,7cc',
    cambio: 'Manual',
    consumo: '42 km/l',
    precoDia: 89,
    imagem: 'assets/images/CG-160-Start-2021.jpg',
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
  ),
  Moto(
    id: 'xmax-300', 
    nome: 'Yamaha XMAX 300',
    categoria: 'Scooter',
    cilindrada: '292cc',
    cambio: 'Automático',
    consumo: '30 km/l',
    precoDia: 250,
    imagem: 'assets/images/Yamaha-XMAX-300.jpg', ///alterar foto para uma nova moto 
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
  ),
  Moto(
    id: 'CB 600 F',
    nome: 'Honda CB 600 F Hornet',
    categoria: 'Esportiva',
    cilindrada: '600cc',
    cambio: 'Manual',
    consumo: '22 km/l',
    precoDia: 299,
    imagem: 'assets/images/Honda-CB-600-F-Hornet.jpg',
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
