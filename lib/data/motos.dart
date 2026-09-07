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
    imagem: 'assets/images/moto-cg160.jpg',
    destaque: 'Mais alugada',
  ),
  Moto(
    id: 'biz-125',
    nome: 'Honda Biz 125',
    categoria: 'Scooter',
    cilindrada: '125cc',
    cambio: 'Automatico',
    consumo: '45 km/l',
    precoDia: 69,
    imagem: 'assets/images/moto-biz125.jpg',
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
    imagem: 'assets/images/moto-fazer250.jpg',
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
    nome: 'Yamaha Lander 250',
    categoria: 'Trail',
    cilindrada: '250cc',
    cambio: 'Manual',
    consumo: '28 km/l',
    precoDia: 159,
    imagem: 'assets/images/moto-lander250.jpg',
  ),
  Moto(
    id: 'xre-300',
    nome: 'Honda XRE 300',
    categoria: 'Trail',
    cilindrada: '300cc',
    cambio: 'Manual',
    consumo: '26 km/l',
    precoDia: 189,
    imagem: 'assets/images/moto-xre300.jpg',
    destaque: 'Aventura',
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
