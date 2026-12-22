import 'package:dugunplan/features/account/domain/account_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AC-3.6 e-posta', () {
    test('boş ve boşluklu değer', () {
      expect(emailError(''), 'E-posta adresini yaz.');
      expect(emailError('   '), 'E-posta adresini yaz.');
      expect(emailError(null), 'E-posta adresini yaz.');
    });
    test('biçim', () {
      expect(emailError(' ayse@ornek.com '), isNull);
      for (final bad in ['ayse', 'ayse@ornek', '@ornek.com', 'a b@c.d']) {
        expect(emailError(bad), 'Geçerli bir e-posta adresi yaz.', reason: bad);
      }
    });
    test('254 karakter kabul, 255 ret', () {
      String of(int length) => '${'a' * (length - 10)}@ornek.com';
      expect(of(254).length, 254);
      expect(emailError(of(254)), isNull);
      expect(emailError(of(255)), 'Geçerli bir e-posta adresi yaz.');
    });
  });

  group('AC-3.6 şifre', () {
    const rule = 'Şifre en az 8 karakter olmalı, harf ve rakam içermeli.';
    test('giriş şifresinde yalnız boşluk denetlenir', () {
      expect(loginPasswordError(''), 'Şifreni yaz.');
      expect(loginPasswordError('a'), isNull);
    });
    test('7, 8, 128 ve 129 karakter', () {
      expect(newPasswordError('abcdef1'), rule);
      expect(newPasswordError('abcdefg1'), isNull);
      expect(newPasswordError('${'a' * 127}1'), isNull);
      expect(newPasswordError('${'a' * 128}1'), rule);
    });
    test('harf ve rakam zorunlu, Türkçe harf sayılır', () {
      expect(newPasswordError('12345678'), rule);
      expect(newPasswordError('abcdefgh'), rule);
      expect(newPasswordError('çğışöü12'), isNull);
    });
    test('şifre kırpılmaz', () {
      expect(newPasswordError(' abcde1 '), isNull);
      expect(repeatPasswordError('abc', 'abc '), 'Şifreler aynı değil.');
      expect(repeatPasswordError('abc1', 'abc1'), isNull);
    });
  });

  group('AC-3.6 ad', () {
    test('kırpılmış 2–60 karakter', () {
      const rule = 'Ad 2 ile 60 karakter arasında olmalı.';
      expect(nameError(' a '), rule);
      expect(nameError(' ab '), isNull);
      expect(nameError('a' * 60), isNull);
      expect(nameError('a' * 61), rule);
    });
  });

  group('AC-3.6 baş harfler', () {
    test('Türkçe büyük harf kuralı', () {
      expect(initialsOf('ilgın gol'), 'İG');
      expect(initialsOf('Işıl'), 'I');
      expect(initialsOf('ışıl'), 'I');
      expect(initialsOf('çağrı ünal'), 'ÇÜ');
      expect(initialsOf('  ayşe   yılmaz kaya '), 'AK');
    });
    test('tek harf, harfsiz kelime ve boş ad', () {
      expect(initialsOf('a'), 'A');
      expect(initialsOf('123'), '?');
      expect(initialsOf('ayşe 123'), 'A');
      expect(initialsOf('   '), '?');
    });
  });
}
