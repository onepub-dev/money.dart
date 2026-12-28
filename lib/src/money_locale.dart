import 'package:meta/meta.dart';

import 'common_currencies.g.dart';
import 'currency.dart';
import 'system_locale.dart';

part 'money_locale.g.dart';

/// Immutable locale data used to present monetary amounts, separate from
/// [Currency] identity and ledger precision.
class MoneyLocaleProfile {
  /// Number decimals (using currency-specific separators when provided).
  final String decimalSeparator;

  /// Number grouping separator.
  final String groupSeparator;

  /// The ten digits in value order, which may contain supplementary runes.
  final String digits;

  /// Localized plus sign, including any directional marks.
  final String plusSign;

  /// Localized minus sign, including any directional marks.
  final String minusSign;

  /// Minimum digits preceding the first group separator.
  final int minimumGroupingDigits;

  /// CLDR currency pattern (¤ marks the currency symbol).
  final String standardPattern;

  /// CLDR accounting pattern.
  final String accountingPattern;

  /// Standard pattern for an alphabetic symbol adjacent to the number.
  final String? standardAlphaPattern;

  /// Accounting pattern for an alphabetic symbol adjacent to the number.
  final String? accountingAlphaPattern;

  const MoneyLocaleProfile._(
    this.decimalSeparator,
    this.groupSeparator,
    this.digits,
    this.plusSign,
    this.minusSign,
    this.minimumGroupingDigits,
    this.standardPattern,
    this.accountingPattern,
    this.standardAlphaPattern,
    this.accountingAlphaPattern,
  );
}

/// Locale-specific overrides supplied by CLDR for one currency.
class CurrencyLocaleOverride {
  /// Explicit standard currency pattern override, if available.
  final String? pattern;

  /// Explicit monetary decimal separator, if available.
  final String? decimalSeparator;

  /// Explicit monetary grouping separator, if available.
  final String? groupSeparator;

  const CurrencyLocaleOverride._(
    this.pattern,
    this.decimalSeparator,
    this.groupSeparator,
  );
}

class _LocaleData {
  final String defaultSystem;
  final Map<String, int> systems;
  final int symbolMap;
  final int overrideMap;

  const _LocaleData(
    this.defaultSystem,
    this.systems,
    this.symbolMap,
    this.overrideMap,
  );
}

/// A typed, immutable CLDR locale for exact monetary formatting and parsing.
///
/// Locale selection neither converts currency nor changes stored precision.
/// Prefer generated constants such as [MoneyLocale.enUS] and
/// [MoneyLocale.arLB] or [lookup] at external BCP 47 boundaries.
@immutable
final class MoneyLocale {
  final String _localeId;
  final int _dataIndex;
  final String? _numberingOverride;

  const MoneyLocale._(
    this._localeId,
    this._dataIndex, [
    this._numberingOverride,
  ]);

  // BEGIN GENERATED LOCALE CONSTANTS
  /// CLDR locale aa.
  static const aa = MoneyLocale._('aa', 0);

  /// CLDR locale aa-DJ.
  static const aaDJ = MoneyLocale._('aa-DJ', 1);

  /// CLDR locale aa-ER.
  static const aaER = MoneyLocale._('aa-ER', 2);

  /// CLDR locale aa-ET.
  static const aaET = MoneyLocale._('aa-ET', 0);

  /// CLDR locale ab.
  static const ab = MoneyLocale._('ab', 3);

  /// CLDR locale ab-GE.
  static const abGE = MoneyLocale._('ab-GE', 3);

  /// CLDR locale af.
  static const af = MoneyLocale._('af', 4);

  /// CLDR locale af-NA.
  static const afNA = MoneyLocale._('af-NA', 5);

  /// CLDR locale af-ZA.
  static const afZA = MoneyLocale._('af-ZA', 4);

  /// CLDR locale agq.
  static const agq = MoneyLocale._('agq', 6);

  /// CLDR locale agq-CM.
  static const agqCM = MoneyLocale._('agq-CM', 6);

  /// CLDR locale ak.
  static const ak = MoneyLocale._('ak', 7);

  /// CLDR locale ak-GH.
  static const akGH = MoneyLocale._('ak-GH', 7);

  /// CLDR locale am.
  static const am = MoneyLocale._('am', 8);

  /// CLDR locale am-ET.
  static const amET = MoneyLocale._('am-ET', 8);

  /// CLDR locale an.
  static const an = MoneyLocale._('an', 9);

  /// CLDR locale an-ES.
  static const anES = MoneyLocale._('an-ES', 9);

  /// CLDR locale ann.
  static const ann = MoneyLocale._('ann', 10);

  /// CLDR locale ann-NG.
  static const annNG = MoneyLocale._('ann-NG', 10);

  /// CLDR locale apc.
  static const apc = MoneyLocale._('apc', 11);

  /// CLDR locale apc-SY.
  static const apcSY = MoneyLocale._('apc-SY', 11);

  /// CLDR locale ar.
  static const ar = MoneyLocale._('ar', 12);

  /// CLDR locale ar-001.
  static const ar001 = MoneyLocale._('ar-001', 12);

  /// CLDR locale ar-AE.
  static const arAE = MoneyLocale._('ar-AE', 12);

  /// CLDR locale ar-BH.
  static const arBH = MoneyLocale._('ar-BH', 13);

  /// CLDR locale ar-DJ.
  static const arDJ = MoneyLocale._('ar-DJ', 14);

  /// CLDR locale ar-DZ.
  static const arDZ = MoneyLocale._('ar-DZ', 15);

  /// CLDR locale ar-EG.
  static const arEG = MoneyLocale._('ar-EG', 13);

  /// CLDR locale ar-EH.
  static const arEH = MoneyLocale._('ar-EH', 12);

  /// CLDR locale ar-ER.
  static const arER = MoneyLocale._('ar-ER', 16);

  /// CLDR locale ar-IL.
  static const arIL = MoneyLocale._('ar-IL', 13);

  /// CLDR locale ar-IQ.
  static const arIQ = MoneyLocale._('ar-IQ', 13);

  /// CLDR locale ar-JO.
  static const arJO = MoneyLocale._('ar-JO', 13);

  /// CLDR locale ar-KM.
  static const arKM = MoneyLocale._('ar-KM', 17);

  /// CLDR locale ar-KW.
  static const arKW = MoneyLocale._('ar-KW', 13);

  /// CLDR locale ar-LB.
  static const arLB = MoneyLocale._('ar-LB', 18);

  /// CLDR locale ar-LY.
  static const arLY = MoneyLocale._('ar-LY', 15);

  /// CLDR locale ar-MA.
  static const arMA = MoneyLocale._('ar-MA', 15);

  /// CLDR locale ar-MR.
  static const arMR = MoneyLocale._('ar-MR', 19);

  /// CLDR locale ar-OM.
  static const arOM = MoneyLocale._('ar-OM', 13);

  /// CLDR locale ar-PS.
  static const arPS = MoneyLocale._('ar-PS', 13);

  /// CLDR locale ar-QA.
  static const arQA = MoneyLocale._('ar-QA', 13);

  /// CLDR locale ar-SA.
  static const arSA = MoneyLocale._('ar-SA', 13);

  /// CLDR locale ar-SD.
  static const arSD = MoneyLocale._('ar-SD', 13);

  /// CLDR locale ar-SO.
  static const arSO = MoneyLocale._('ar-SO', 20);

  /// CLDR locale ar-SS.
  static const arSS = MoneyLocale._('ar-SS', 21);

  /// CLDR locale ar-SY.
  static const arSY = MoneyLocale._('ar-SY', 13);

  /// CLDR locale ar-TD.
  static const arTD = MoneyLocale._('ar-TD', 13);

  /// CLDR locale ar-TN.
  static const arTN = MoneyLocale._('ar-TN', 15);

  /// CLDR locale ar-YE.
  static const arYE = MoneyLocale._('ar-YE', 13);

  /// CLDR locale arn.
  static const arn = MoneyLocale._('arn', 22);

  /// CLDR locale arn-CL.
  static const arnCL = MoneyLocale._('arn-CL', 22);

  /// CLDR locale as.
  static const asLocale = MoneyLocale._('as', 23);

  /// CLDR locale as-IN.
  static const asIN = MoneyLocale._('as-IN', 23);

  /// CLDR locale asa.
  static const asa = MoneyLocale._('asa', 24);

  /// CLDR locale asa-TZ.
  static const asaTZ = MoneyLocale._('asa-TZ', 24);

  /// CLDR locale ast.
  static const ast = MoneyLocale._('ast', 25);

  /// CLDR locale ast-ES.
  static const astES = MoneyLocale._('ast-ES', 25);

  /// CLDR locale az.
  static const az = MoneyLocale._('az', 26);

  /// CLDR locale az-Arab.
  static const azArab = MoneyLocale._('az-Arab', 27);

  /// CLDR locale az-Arab-IQ.
  static const azArabIQ = MoneyLocale._('az-Arab-IQ', 27);

  /// CLDR locale az-Arab-IR.
  static const azArabIR = MoneyLocale._('az-Arab-IR', 27);

  /// CLDR locale az-Arab-TR.
  static const azArabTR = MoneyLocale._('az-Arab-TR', 27);

  /// CLDR locale az-Cyrl.
  static const azCyrl = MoneyLocale._('az-Cyrl', 28);

  /// CLDR locale az-Cyrl-AZ.
  static const azCyrlAZ = MoneyLocale._('az-Cyrl-AZ', 28);

  /// CLDR locale az-Latn.
  static const azLatn = MoneyLocale._('az-Latn', 26);

  /// CLDR locale az-Latn-AZ.
  static const azLatnAZ = MoneyLocale._('az-Latn-AZ', 26);

  /// CLDR locale ba.
  static const ba = MoneyLocale._('ba', 29);

  /// CLDR locale ba-RU.
  static const baRU = MoneyLocale._('ba-RU', 29);

  /// CLDR locale bal.
  static const bal = MoneyLocale._('bal', 22);

  /// CLDR locale bal-Arab.
  static const balArab = MoneyLocale._('bal-Arab', 22);

  /// CLDR locale bal-Arab-PK.
  static const balArabPK = MoneyLocale._('bal-Arab-PK', 22);

  /// CLDR locale bal-Latn.
  static const balLatn = MoneyLocale._('bal-Latn', 30);

  /// CLDR locale bal-Latn-PK.
  static const balLatnPK = MoneyLocale._('bal-Latn-PK', 30);

  /// CLDR locale bas.
  static const bas = MoneyLocale._('bas', 31);

  /// CLDR locale bas-CM.
  static const basCM = MoneyLocale._('bas-CM', 31);

  /// CLDR locale be.
  static const be = MoneyLocale._('be', 32);

  /// CLDR locale be-BY.
  static const beBY = MoneyLocale._('be-BY', 32);

  /// CLDR locale be-tarask.
  static const beTarask = MoneyLocale._('be-tarask', 32);

  /// CLDR locale bem.
  static const bem = MoneyLocale._('bem', 33);

  /// CLDR locale bem-ZM.
  static const bemZM = MoneyLocale._('bem-ZM', 33);

  /// CLDR locale bew.
  static const bew = MoneyLocale._('bew', 22);

  /// CLDR locale bew-ID.
  static const bewID = MoneyLocale._('bew-ID', 22);

  /// CLDR locale bez.
  static const bez = MoneyLocale._('bez', 34);

  /// CLDR locale bez-TZ.
  static const bezTZ = MoneyLocale._('bez-TZ', 34);

  /// CLDR locale bg.
  static const bg = MoneyLocale._('bg', 35);

  /// CLDR locale bg-BG.
  static const bgBG = MoneyLocale._('bg-BG', 35);

  /// CLDR locale bgc.
  static const bgc = MoneyLocale._('bgc', 36);

  /// CLDR locale bgc-IN.
  static const bgcIN = MoneyLocale._('bgc-IN', 36);

  /// CLDR locale bgn.
  static const bgn = MoneyLocale._('bgn', 37);

  /// CLDR locale bgn-AE.
  static const bgnAE = MoneyLocale._('bgn-AE', 37);

  /// CLDR locale bgn-AF.
  static const bgnAF = MoneyLocale._('bgn-AF', 37);

  /// CLDR locale bgn-IR.
  static const bgnIR = MoneyLocale._('bgn-IR', 37);

  /// CLDR locale bgn-OM.
  static const bgnOM = MoneyLocale._('bgn-OM', 37);

  /// CLDR locale bgn-PK.
  static const bgnPK = MoneyLocale._('bgn-PK', 37);

  /// CLDR locale bho.
  static const bho = MoneyLocale._('bho', 38);

  /// CLDR locale bho-IN.
  static const bhoIN = MoneyLocale._('bho-IN', 38);

  /// CLDR locale blo.
  static const blo = MoneyLocale._('blo', 39);

  /// CLDR locale blo-BJ.
  static const bloBJ = MoneyLocale._('blo-BJ', 39);

  /// CLDR locale blt.
  static const blt = MoneyLocale._('blt', 22);

  /// CLDR locale blt-VN.
  static const bltVN = MoneyLocale._('blt-VN', 22);

  /// CLDR locale bm.
  static const bm = MoneyLocale._('bm', 40);

  /// CLDR locale bm-ML.
  static const bmML = MoneyLocale._('bm-ML', 40);

  /// CLDR locale bm-Nkoo.
  static const bmNkoo = MoneyLocale._('bm-Nkoo', 41);

  /// CLDR locale bm-Nkoo-ML.
  static const bmNkooML = MoneyLocale._('bm-Nkoo-ML', 41);

  /// CLDR locale bn.
  static const bn = MoneyLocale._('bn', 42);

  /// CLDR locale bn-BD.
  static const bnBD = MoneyLocale._('bn-BD', 42);

  /// CLDR locale bn-IN.
  static const bnIN = MoneyLocale._('bn-IN', 43);

  /// CLDR locale bo.
  static const bo = MoneyLocale._('bo', 44);

  /// CLDR locale bo-CN.
  static const boCN = MoneyLocale._('bo-CN', 44);

  /// CLDR locale bo-IN.
  static const boIN = MoneyLocale._('bo-IN', 45);

  /// CLDR locale bqi.
  static const bqi = MoneyLocale._('bqi', 46);

  /// CLDR locale bqi-IR.
  static const bqiIR = MoneyLocale._('bqi-IR', 46);

  /// CLDR locale br.
  static const br = MoneyLocale._('br', 47);

  /// CLDR locale br-FR.
  static const brFR = MoneyLocale._('br-FR', 47);

  /// CLDR locale brx.
  static const brx = MoneyLocale._('brx', 48);

  /// CLDR locale brx-IN.
  static const brxIN = MoneyLocale._('brx-IN', 48);

  /// CLDR locale bs.
  static const bs = MoneyLocale._('bs', 49);

  /// CLDR locale bs-Cyrl.
  static const bsCyrl = MoneyLocale._('bs-Cyrl', 50);

  /// CLDR locale bs-Cyrl-BA.
  static const bsCyrlBA = MoneyLocale._('bs-Cyrl-BA', 50);

  /// CLDR locale bs-Latn.
  static const bsLatn = MoneyLocale._('bs-Latn', 49);

  /// CLDR locale bs-Latn-BA.
  static const bsLatnBA = MoneyLocale._('bs-Latn-BA', 49);

  /// CLDR locale bss.
  static const bss = MoneyLocale._('bss', 22);

  /// CLDR locale bss-CM.
  static const bssCM = MoneyLocale._('bss-CM', 22);

  /// CLDR locale bua.
  static const bua = MoneyLocale._('bua', 31);

  /// CLDR locale bua-RU.
  static const buaRU = MoneyLocale._('bua-RU', 31);

  /// CLDR locale byn.
  static const byn = MoneyLocale._('byn', 51);

  /// CLDR locale byn-ER.
  static const bynER = MoneyLocale._('byn-ER', 51);

  /// CLDR locale ca.
  static const ca = MoneyLocale._('ca', 52);

  /// CLDR locale ca-AD.
  static const caAD = MoneyLocale._('ca-AD', 52);

  /// CLDR locale ca-ES.
  static const caES = MoneyLocale._('ca-ES', 52);

  /// CLDR locale ca-ES-valencia.
  static const caESValencia = MoneyLocale._('ca-ES-valencia', 52);

  /// CLDR locale ca-FR.
  static const caFR = MoneyLocale._('ca-FR', 53);

  /// CLDR locale ca-IT.
  static const caIT = MoneyLocale._('ca-IT', 52);

  /// CLDR locale cad.
  static const cad = MoneyLocale._('cad', 54);

  /// CLDR locale cad-US.
  static const cadUS = MoneyLocale._('cad-US', 54);

  /// CLDR locale cch.
  static const cch = MoneyLocale._('cch', 10);

  /// CLDR locale cch-NG.
  static const cchNG = MoneyLocale._('cch-NG', 10);

  /// CLDR locale ccp.
  static const ccp = MoneyLocale._('ccp', 55);

  /// CLDR locale ccp-BD.
  static const ccpBD = MoneyLocale._('ccp-BD', 55);

  /// CLDR locale ccp-IN.
  static const ccpIN = MoneyLocale._('ccp-IN', 55);

  /// CLDR locale ce.
  static const ce = MoneyLocale._('ce', 56);

  /// CLDR locale ce-RU.
  static const ceRU = MoneyLocale._('ce-RU', 56);

  /// CLDR locale ceb.
  static const ceb = MoneyLocale._('ceb', 57);

  /// CLDR locale ceb-PH.
  static const cebPH = MoneyLocale._('ceb-PH', 57);

  /// CLDR locale cgg.
  static const cgg = MoneyLocale._('cgg', 58);

  /// CLDR locale cgg-UG.
  static const cggUG = MoneyLocale._('cgg-UG', 58);

  /// CLDR locale cho.
  static const cho = MoneyLocale._('cho', 22);

  /// CLDR locale cho-US.
  static const choUS = MoneyLocale._('cho-US', 22);

  /// CLDR locale chr.
  static const chr = MoneyLocale._('chr', 59);

  /// CLDR locale chr-US.
  static const chrUS = MoneyLocale._('chr-US', 59);

  /// CLDR locale cic.
  static const cic = MoneyLocale._('cic', 54);

  /// CLDR locale cic-US.
  static const cicUS = MoneyLocale._('cic-US', 54);

  /// CLDR locale ckb.
  static const ckb = MoneyLocale._('ckb', 60);

  /// CLDR locale ckb-IQ.
  static const ckbIQ = MoneyLocale._('ckb-IQ', 60);

  /// CLDR locale ckb-IR.
  static const ckbIR = MoneyLocale._('ckb-IR', 60);

  /// CLDR locale co.
  static const co = MoneyLocale._('co', 61);

  /// CLDR locale co-FR.
  static const coFR = MoneyLocale._('co-FR', 61);

  /// CLDR locale cop.
  static const cop = MoneyLocale._('cop', 22);

  /// CLDR locale cop-EG.
  static const copEG = MoneyLocale._('cop-EG', 22);

  /// CLDR locale cs.
  static const cs = MoneyLocale._('cs', 62);

  /// CLDR locale cs-CZ.
  static const csCZ = MoneyLocale._('cs-CZ', 62);

  /// CLDR locale csw.
  static const csw = MoneyLocale._('csw', 22);

  /// CLDR locale csw-CA.
  static const cswCA = MoneyLocale._('csw-CA', 22);

  /// CLDR locale cu.
  static const cu = MoneyLocale._('cu', 63);

  /// CLDR locale cu-RU.
  static const cuRU = MoneyLocale._('cu-RU', 63);

  /// CLDR locale cv.
  static const cv = MoneyLocale._('cv', 64);

  /// CLDR locale cv-RU.
  static const cvRU = MoneyLocale._('cv-RU', 64);

  /// CLDR locale cy.
  static const cy = MoneyLocale._('cy', 65);

  /// CLDR locale cy-GB.
  static const cyGB = MoneyLocale._('cy-GB', 65);

  /// CLDR locale da.
  static const da = MoneyLocale._('da', 66);

  /// CLDR locale da-DK.
  static const daDK = MoneyLocale._('da-DK', 66);

  /// CLDR locale da-GL.
  static const daGL = MoneyLocale._('da-GL', 66);

  /// CLDR locale dav.
  static const dav = MoneyLocale._('dav', 67);

  /// CLDR locale dav-KE.
  static const davKE = MoneyLocale._('dav-KE', 67);

  /// CLDR locale de.
  static const de = MoneyLocale._('de', 68);

  /// CLDR locale de-AT.
  static const deAT = MoneyLocale._('de-AT', 69);

  /// CLDR locale de-BE.
  static const deBE = MoneyLocale._('de-BE', 68);

  /// CLDR locale de-CH.
  static const deCH = MoneyLocale._('de-CH', 70);

  /// CLDR locale de-DE.
  static const deDE = MoneyLocale._('de-DE', 68);

  /// CLDR locale de-IT.
  static const deIT = MoneyLocale._('de-IT', 68);

  /// CLDR locale de-LI.
  static const deLI = MoneyLocale._('de-LI', 71);

  /// CLDR locale de-LU.
  static const deLU = MoneyLocale._('de-LU', 72);

  /// CLDR locale dje.
  static const dje = MoneyLocale._('dje', 73);

  /// CLDR locale dje-NE.
  static const djeNE = MoneyLocale._('dje-NE', 73);

  /// CLDR locale doi.
  static const doi = MoneyLocale._('doi', 74);

  /// CLDR locale doi-IN.
  static const doiIN = MoneyLocale._('doi-IN', 74);

  /// CLDR locale dsb.
  static const dsb = MoneyLocale._('dsb', 75);

  /// CLDR locale dsb-DE.
  static const dsbDE = MoneyLocale._('dsb-DE', 75);

  /// CLDR locale dua.
  static const dua = MoneyLocale._('dua', 31);

  /// CLDR locale dua-CM.
  static const duaCM = MoneyLocale._('dua-CM', 31);

  /// CLDR locale dv.
  static const dv = MoneyLocale._('dv', 76);

  /// CLDR locale dv-MV.
  static const dvMV = MoneyLocale._('dv-MV', 76);

  /// CLDR locale dyo.
  static const dyo = MoneyLocale._('dyo', 31);

  /// CLDR locale dyo-SN.
  static const dyoSN = MoneyLocale._('dyo-SN', 31);

  /// CLDR locale dz.
  static const dz = MoneyLocale._('dz', 77);

  /// CLDR locale dz-BT.
  static const dzBT = MoneyLocale._('dz-BT', 77);

  /// CLDR locale ebu.
  static const ebu = MoneyLocale._('ebu', 67);

  /// CLDR locale ebu-KE.
  static const ebuKE = MoneyLocale._('ebu-KE', 67);

  /// CLDR locale ee.
  static const ee = MoneyLocale._('ee', 78);

  /// CLDR locale ee-GH.
  static const eeGH = MoneyLocale._('ee-GH', 78);

  /// CLDR locale ee-TG.
  static const eeTG = MoneyLocale._('ee-TG', 78);

  /// CLDR locale el.
  static const el = MoneyLocale._('el', 79);

  /// CLDR locale el-CY.
  static const elCY = MoneyLocale._('el-CY', 79);

  /// CLDR locale el-GR.
  static const elGR = MoneyLocale._('el-GR', 79);

  /// CLDR locale el-polyton.
  static const elPolyton = MoneyLocale._('el-polyton', 79);

  /// CLDR locale en.
  static const en = MoneyLocale._('en', 80);

  /// CLDR locale en-001.
  static const en001 = MoneyLocale._('en-001', 81);

  /// CLDR locale en-150.
  static const en150 = MoneyLocale._('en-150', 82);

  /// CLDR locale en-AE.
  static const enAE = MoneyLocale._('en-AE', 80);

  /// CLDR locale en-AG.
  static const enAG = MoneyLocale._('en-AG', 83);

  /// CLDR locale en-AI.
  static const enAI = MoneyLocale._('en-AI', 83);

  /// CLDR locale en-AS.
  static const enAS = MoneyLocale._('en-AS', 80);

  /// CLDR locale en-AT.
  static const enAT = MoneyLocale._('en-AT', 84);

  /// CLDR locale en-AU.
  static const enAU = MoneyLocale._('en-AU', 85);

  /// CLDR locale en-BB.
  static const enBB = MoneyLocale._('en-BB', 86);

  /// CLDR locale en-BE.
  static const enBE = MoneyLocale._('en-BE', 87);

  /// CLDR locale en-BI.
  static const enBI = MoneyLocale._('en-BI', 88);

  /// CLDR locale en-BM.
  static const enBM = MoneyLocale._('en-BM', 89);

  /// CLDR locale en-BS.
  static const enBS = MoneyLocale._('en-BS', 90);

  /// CLDR locale en-BW.
  static const enBW = MoneyLocale._('en-BW', 91);

  /// CLDR locale en-BZ.
  static const enBZ = MoneyLocale._('en-BZ', 92);

  /// CLDR locale en-CA.
  static const enCA = MoneyLocale._('en-CA', 93);

  /// CLDR locale en-CC.
  static const enCC = MoneyLocale._('en-CC', 94);

  /// CLDR locale en-CH.
  static const enCH = MoneyLocale._('en-CH', 95);

  /// CLDR locale en-CK.
  static const enCK = MoneyLocale._('en-CK', 96);

  /// CLDR locale en-CM.
  static const enCM = MoneyLocale._('en-CM', 81);

  /// CLDR locale en-CX.
  static const enCX = MoneyLocale._('en-CX', 94);

  /// CLDR locale en-CY.
  static const enCY = MoneyLocale._('en-CY', 81);

  /// CLDR locale en-CZ.
  static const enCZ = MoneyLocale._('en-CZ', 97);

  /// CLDR locale en-DE.
  static const enDE = MoneyLocale._('en-DE', 87);

  /// CLDR locale en-DG.
  static const enDG = MoneyLocale._('en-DG', 81);

  /// CLDR locale en-DK.
  static const enDK = MoneyLocale._('en-DK', 98);

  /// CLDR locale en-DM.
  static const enDM = MoneyLocale._('en-DM', 83);

  /// CLDR locale en-Dsrt.
  static const enDsrt = MoneyLocale._('en-Dsrt', 54);

  /// CLDR locale en-Dsrt-US.
  static const enDsrtUS = MoneyLocale._('en-Dsrt-US', 54);

  /// CLDR locale en-EE.
  static const enEE = MoneyLocale._('en-EE', 97);

  /// CLDR locale en-ER.
  static const enER = MoneyLocale._('en-ER', 99);

  /// CLDR locale en-ES.
  static const enES = MoneyLocale._('en-ES', 87);

  /// CLDR locale en-FI.
  static const enFI = MoneyLocale._('en-FI', 97);

  /// CLDR locale en-FJ.
  static const enFJ = MoneyLocale._('en-FJ', 100);

  /// CLDR locale en-FK.
  static const enFK = MoneyLocale._('en-FK', 101);

  /// CLDR locale en-FM.
  static const enFM = MoneyLocale._('en-FM', 81);

  /// CLDR locale en-FR.
  static const enFR = MoneyLocale._('en-FR', 102);

  /// CLDR locale en-GB.
  static const enGB = MoneyLocale._('en-GB', 81);

  /// CLDR locale en-GD.
  static const enGD = MoneyLocale._('en-GD', 83);

  /// CLDR locale en-GE.
  static const enGE = MoneyLocale._('en-GE', 103);

  /// CLDR locale en-GG.
  static const enGG = MoneyLocale._('en-GG', 81);

  /// CLDR locale en-GH.
  static const enGH = MoneyLocale._('en-GH', 104);

  /// CLDR locale en-GI.
  static const enGI = MoneyLocale._('en-GI', 105);

  /// CLDR locale en-GM.
  static const enGM = MoneyLocale._('en-GM', 106);

  /// CLDR locale en-GS.
  static const enGS = MoneyLocale._('en-GS', 81);

  /// CLDR locale en-GU.
  static const enGU = MoneyLocale._('en-GU', 80);

  /// CLDR locale en-GY.
  static const enGY = MoneyLocale._('en-GY', 107);

  /// CLDR locale en-HK.
  static const enHK = MoneyLocale._('en-HK', 81);

  /// CLDR locale en-HU.
  static const enHU = MoneyLocale._('en-HU', 97);

  /// CLDR locale en-ID.
  static const enID = MoneyLocale._('en-ID', 108);

  /// CLDR locale en-IE.
  static const enIE = MoneyLocale._('en-IE', 81);

  /// CLDR locale en-IL.
  static const enIL = MoneyLocale._('en-IL', 81);

  /// CLDR locale en-IM.
  static const enIM = MoneyLocale._('en-IM', 81);

  /// CLDR locale en-IN.
  static const enIN = MoneyLocale._('en-IN', 109);

  /// CLDR locale en-IO.
  static const enIO = MoneyLocale._('en-IO', 81);

  /// CLDR locale en-IT.
  static const enIT = MoneyLocale._('en-IT', 87);

  /// CLDR locale en-JE.
  static const enJE = MoneyLocale._('en-JE', 81);

  /// CLDR locale en-JM.
  static const enJM = MoneyLocale._('en-JM', 110);

  /// CLDR locale en-JP.
  static const enJP = MoneyLocale._('en-JP', 80);

  /// CLDR locale en-KE.
  static const enKE = MoneyLocale._('en-KE', 111);

  /// CLDR locale en-KI.
  static const enKI = MoneyLocale._('en-KI', 94);

  /// CLDR locale en-KN.
  static const enKN = MoneyLocale._('en-KN', 83);

  /// CLDR locale en-KY.
  static const enKY = MoneyLocale._('en-KY', 112);

  /// CLDR locale en-LC.
  static const enLC = MoneyLocale._('en-LC', 83);

  /// CLDR locale en-LR.
  static const enLR = MoneyLocale._('en-LR', 113);

  /// CLDR locale en-LS.
  static const enLS = MoneyLocale._('en-LS', 114);

  /// CLDR locale en-LT.
  static const enLT = MoneyLocale._('en-LT', 97);

  /// CLDR locale en-LV.
  static const enLV = MoneyLocale._('en-LV', 97);

  /// CLDR locale en-MG.
  static const enMG = MoneyLocale._('en-MG', 115);

  /// CLDR locale en-MH.
  static const enMH = MoneyLocale._('en-MH', 80);

  /// CLDR locale en-MO.
  static const enMO = MoneyLocale._('en-MO', 116);

  /// CLDR locale en-MP.
  static const enMP = MoneyLocale._('en-MP', 80);

  /// CLDR locale en-MS.
  static const enMS = MoneyLocale._('en-MS', 83);

  /// CLDR locale en-MT.
  static const enMT = MoneyLocale._('en-MT', 117);

  /// CLDR locale en-MU.
  static const enMU = MoneyLocale._('en-MU', 118);

  /// CLDR locale en-MV.
  static const enMV = MoneyLocale._('en-MV', 119);

  /// CLDR locale en-MW.
  static const enMW = MoneyLocale._('en-MW', 120);

  /// CLDR locale en-MY.
  static const enMY = MoneyLocale._('en-MY', 121);

  /// CLDR locale en-NA.
  static const enNA = MoneyLocale._('en-NA', 122);

  /// CLDR locale en-NF.
  static const enNF = MoneyLocale._('en-NF', 94);

  /// CLDR locale en-NG.
  static const enNG = MoneyLocale._('en-NG', 123);

  /// CLDR locale en-NL.
  static const enNL = MoneyLocale._('en-NL', 124);

  /// CLDR locale en-NO.
  static const enNO = MoneyLocale._('en-NO', 125);

  /// CLDR locale en-NR.
  static const enNR = MoneyLocale._('en-NR', 94);

  /// CLDR locale en-NU.
  static const enNU = MoneyLocale._('en-NU', 96);

  /// CLDR locale en-NZ.
  static const enNZ = MoneyLocale._('en-NZ', 96);

  /// CLDR locale en-PG.
  static const enPG = MoneyLocale._('en-PG', 126);

  /// CLDR locale en-PH.
  static const enPH = MoneyLocale._('en-PH', 80);

  /// CLDR locale en-PK.
  static const enPK = MoneyLocale._('en-PK', 127);

  /// CLDR locale en-PL.
  static const enPL = MoneyLocale._('en-PL', 128);

  /// CLDR locale en-PN.
  static const enPN = MoneyLocale._('en-PN', 96);

  /// CLDR locale en-PR.
  static const enPR = MoneyLocale._('en-PR', 80);

  /// CLDR locale en-PT.
  static const enPT = MoneyLocale._('en-PT', 129);

  /// CLDR locale en-PW.
  static const enPW = MoneyLocale._('en-PW', 81);

  /// CLDR locale en-RO.
  static const enRO = MoneyLocale._('en-RO', 128);

  /// CLDR locale en-RW.
  static const enRW = MoneyLocale._('en-RW', 130);

  /// CLDR locale en-SB.
  static const enSB = MoneyLocale._('en-SB', 131);

  /// CLDR locale en-SC.
  static const enSC = MoneyLocale._('en-SC', 132);

  /// CLDR locale en-SD.
  static const enSD = MoneyLocale._('en-SD', 81);

  /// CLDR locale en-SE.
  static const enSE = MoneyLocale._('en-SE', 133);

  /// CLDR locale en-SG.
  static const enSG = MoneyLocale._('en-SG', 134);

  /// CLDR locale en-SH.
  static const enSH = MoneyLocale._('en-SH', 135);

  /// CLDR locale en-SI.
  static const enSI = MoneyLocale._('en-SI', 128);

  /// CLDR locale en-SK.
  static const enSK = MoneyLocale._('en-SK', 129);

  /// CLDR locale en-SL.
  static const enSL = MoneyLocale._('en-SL', 136);

  /// CLDR locale en-SS.
  static const enSS = MoneyLocale._('en-SS', 137);

  /// CLDR locale en-SX.
  static const enSX = MoneyLocale._('en-SX', 138);

  /// CLDR locale en-SZ.
  static const enSZ = MoneyLocale._('en-SZ', 139);

  /// CLDR locale en-Shaw.
  static const enShaw = MoneyLocale._('en-Shaw', 22);

  /// CLDR locale en-Shaw-GB.
  static const enShawGB = MoneyLocale._('en-Shaw-GB', 22);

  /// CLDR locale en-TC.
  static const enTC = MoneyLocale._('en-TC', 81);

  /// CLDR locale en-TK.
  static const enTK = MoneyLocale._('en-TK', 96);

  /// CLDR locale en-TO.
  static const enTO = MoneyLocale._('en-TO', 140);

  /// CLDR locale en-TT.
  static const enTT = MoneyLocale._('en-TT', 141);

  /// CLDR locale en-TV.
  static const enTV = MoneyLocale._('en-TV', 94);

  /// CLDR locale en-TZ.
  static const enTZ = MoneyLocale._('en-TZ', 142);

  /// CLDR locale en-UA.
  static const enUA = MoneyLocale._('en-UA', 97);

  /// CLDR locale en-UG.
  static const enUG = MoneyLocale._('en-UG', 143);

  /// CLDR locale en-UM.
  static const enUM = MoneyLocale._('en-UM', 80);

  /// CLDR locale en-US.
  static const enUS = MoneyLocale._('en-US', 80);

  /// CLDR locale en-VC.
  static const enVC = MoneyLocale._('en-VC', 83);

  /// CLDR locale en-VG.
  static const enVG = MoneyLocale._('en-VG', 81);

  /// CLDR locale en-VI.
  static const enVI = MoneyLocale._('en-VI', 80);

  /// CLDR locale en-VU.
  static const enVU = MoneyLocale._('en-VU', 144);

  /// CLDR locale en-WS.
  static const enWS = MoneyLocale._('en-WS', 145);

  /// CLDR locale en-ZA.
  static const enZA = MoneyLocale._('en-ZA', 146);

  /// CLDR locale en-ZM.
  static const enZM = MoneyLocale._('en-ZM', 147);

  /// CLDR locale en-ZW.
  static const enZW = MoneyLocale._('en-ZW', 81);

  /// CLDR locale eo.
  static const eo = MoneyLocale._('eo', 148);

  /// CLDR locale eo-001.
  static const eo001 = MoneyLocale._('eo-001', 148);

  /// CLDR locale es.
  static const es = MoneyLocale._('es', 149);

  /// CLDR locale es-419.
  static const es419 = MoneyLocale._('es-419', 150);

  /// CLDR locale es-AR.
  static const esAR = MoneyLocale._('es-AR', 151);

  /// CLDR locale es-BO.
  static const esBO = MoneyLocale._('es-BO', 152);

  /// CLDR locale es-BR.
  static const esBR = MoneyLocale._('es-BR', 153);

  /// CLDR locale es-BZ.
  static const esBZ = MoneyLocale._('es-BZ', 154);

  /// CLDR locale es-CL.
  static const esCL = MoneyLocale._('es-CL', 155);

  /// CLDR locale es-CO.
  static const esCO = MoneyLocale._('es-CO', 156);

  /// CLDR locale es-CR.
  static const esCR = MoneyLocale._('es-CR', 157);

  /// CLDR locale es-CU.
  static const esCU = MoneyLocale._('es-CU', 158);

  /// CLDR locale es-DO.
  static const esDO = MoneyLocale._('es-DO', 159);

  /// CLDR locale es-EA.
  static const esEA = MoneyLocale._('es-EA', 149);

  /// CLDR locale es-EC.
  static const esEC = MoneyLocale._('es-EC', 160);

  /// CLDR locale es-ES.
  static const esES = MoneyLocale._('es-ES', 149);

  /// CLDR locale es-GQ.
  static const esGQ = MoneyLocale._('es-GQ', 161);

  /// CLDR locale es-GT.
  static const esGT = MoneyLocale._('es-GT', 162);

  /// CLDR locale es-HN.
  static const esHN = MoneyLocale._('es-HN', 163);

  /// CLDR locale es-IC.
  static const esIC = MoneyLocale._('es-IC', 149);

  /// CLDR locale es-MX.
  static const esMX = MoneyLocale._('es-MX', 164);

  /// CLDR locale es-NI.
  static const esNI = MoneyLocale._('es-NI', 165);

  /// CLDR locale es-PA.
  static const esPA = MoneyLocale._('es-PA', 166);

  /// CLDR locale es-PE.
  static const esPE = MoneyLocale._('es-PE', 167);

  /// CLDR locale es-PH.
  static const esPH = MoneyLocale._('es-PH', 168);

  /// CLDR locale es-PR.
  static const esPR = MoneyLocale._('es-PR', 169);

  /// CLDR locale es-PY.
  static const esPY = MoneyLocale._('es-PY', 170);

  /// CLDR locale es-SV.
  static const esSV = MoneyLocale._('es-SV', 169);

  /// CLDR locale es-US.
  static const esUS = MoneyLocale._('es-US', 171);

  /// CLDR locale es-UY.
  static const esUY = MoneyLocale._('es-UY', 172);

  /// CLDR locale es-VE.
  static const esVE = MoneyLocale._('es-VE', 173);

  /// CLDR locale et.
  static const et = MoneyLocale._('et', 174);

  /// CLDR locale et-EE.
  static const etEE = MoneyLocale._('et-EE', 174);

  /// CLDR locale eu.
  static const eu = MoneyLocale._('eu', 175);

  /// CLDR locale eu-ES.
  static const euES = MoneyLocale._('eu-ES', 175);

  /// CLDR locale ewo.
  static const ewo = MoneyLocale._('ewo', 31);

  /// CLDR locale ewo-CM.
  static const ewoCM = MoneyLocale._('ewo-CM', 31);

  /// CLDR locale fa.
  static const fa = MoneyLocale._('fa', 176);

  /// CLDR locale fa-AF.
  static const faAF = MoneyLocale._('fa-AF', 177);

  /// CLDR locale fa-IR.
  static const faIR = MoneyLocale._('fa-IR', 176);

  /// CLDR locale ff.
  static const ff = MoneyLocale._('ff', 31);

  /// CLDR locale ff-Adlm.
  static const ffAdlm = MoneyLocale._('ff-Adlm', 178);

  /// CLDR locale ff-Adlm-BF.
  static const ffAdlmBF = MoneyLocale._('ff-Adlm-BF', 179);

  /// CLDR locale ff-Adlm-CM.
  static const ffAdlmCM = MoneyLocale._('ff-Adlm-CM', 179);

  /// CLDR locale ff-Adlm-GH.
  static const ffAdlmGH = MoneyLocale._('ff-Adlm-GH', 180);

  /// CLDR locale ff-Adlm-GM.
  static const ffAdlmGM = MoneyLocale._('ff-Adlm-GM', 181);

  /// CLDR locale ff-Adlm-GN.
  static const ffAdlmGN = MoneyLocale._('ff-Adlm-GN', 178);

  /// CLDR locale ff-Adlm-GW.
  static const ffAdlmGW = MoneyLocale._('ff-Adlm-GW', 179);

  /// CLDR locale ff-Adlm-LR.
  static const ffAdlmLR = MoneyLocale._('ff-Adlm-LR', 182);

  /// CLDR locale ff-Adlm-MR.
  static const ffAdlmMR = MoneyLocale._('ff-Adlm-MR', 183);

  /// CLDR locale ff-Adlm-NE.
  static const ffAdlmNE = MoneyLocale._('ff-Adlm-NE', 179);

  /// CLDR locale ff-Adlm-NG.
  static const ffAdlmNG = MoneyLocale._('ff-Adlm-NG', 184);

  /// CLDR locale ff-Adlm-SL.
  static const ffAdlmSL = MoneyLocale._('ff-Adlm-SL', 185);

  /// CLDR locale ff-Adlm-SN.
  static const ffAdlmSN = MoneyLocale._('ff-Adlm-SN', 179);

  /// CLDR locale ff-Latn.
  static const ffLatn = MoneyLocale._('ff-Latn', 31);

  /// CLDR locale ff-Latn-BF.
  static const ffLatnBF = MoneyLocale._('ff-Latn-BF', 31);

  /// CLDR locale ff-Latn-CM.
  static const ffLatnCM = MoneyLocale._('ff-Latn-CM', 31);

  /// CLDR locale ff-Latn-GH.
  static const ffLatnGH = MoneyLocale._('ff-Latn-GH', 186);

  /// CLDR locale ff-Latn-GM.
  static const ffLatnGM = MoneyLocale._('ff-Latn-GM', 187);

  /// CLDR locale ff-Latn-GN.
  static const ffLatnGN = MoneyLocale._('ff-Latn-GN', 188);

  /// CLDR locale ff-Latn-GW.
  static const ffLatnGW = MoneyLocale._('ff-Latn-GW', 31);

  /// CLDR locale ff-Latn-LR.
  static const ffLatnLR = MoneyLocale._('ff-Latn-LR', 189);

  /// CLDR locale ff-Latn-MR.
  static const ffLatnMR = MoneyLocale._('ff-Latn-MR', 190);

  /// CLDR locale ff-Latn-NE.
  static const ffLatnNE = MoneyLocale._('ff-Latn-NE', 31);

  /// CLDR locale ff-Latn-NG.
  static const ffLatnNG = MoneyLocale._('ff-Latn-NG', 191);

  /// CLDR locale ff-Latn-SL.
  static const ffLatnSL = MoneyLocale._('ff-Latn-SL', 192);

  /// CLDR locale ff-Latn-SN.
  static const ffLatnSN = MoneyLocale._('ff-Latn-SN', 31);

  /// CLDR locale fi.
  static const fi = MoneyLocale._('fi', 193);

  /// CLDR locale fi-FI.
  static const fiFI = MoneyLocale._('fi-FI', 193);

  /// CLDR locale fil.
  static const fil = MoneyLocale._('fil', 194);

  /// CLDR locale fil-PH.
  static const filPH = MoneyLocale._('fil-PH', 194);

  /// CLDR locale fo.
  static const fo = MoneyLocale._('fo', 195);

  /// CLDR locale fo-DK.
  static const foDK = MoneyLocale._('fo-DK', 196);

  /// CLDR locale fo-FO.
  static const foFO = MoneyLocale._('fo-FO', 195);

  /// CLDR locale fr.
  static const fr = MoneyLocale._('fr', 197);

  /// CLDR locale fr-BE.
  static const frBE = MoneyLocale._('fr-BE', 197);

  /// CLDR locale fr-BF.
  static const frBF = MoneyLocale._('fr-BF', 197);

  /// CLDR locale fr-BI.
  static const frBI = MoneyLocale._('fr-BI', 198);

  /// CLDR locale fr-BJ.
  static const frBJ = MoneyLocale._('fr-BJ', 197);

  /// CLDR locale fr-BL.
  static const frBL = MoneyLocale._('fr-BL', 197);

  /// CLDR locale fr-CA.
  static const frCA = MoneyLocale._('fr-CA', 199);

  /// CLDR locale fr-CD.
  static const frCD = MoneyLocale._('fr-CD', 200);

  /// CLDR locale fr-CF.
  static const frCF = MoneyLocale._('fr-CF', 197);

  /// CLDR locale fr-CG.
  static const frCG = MoneyLocale._('fr-CG', 197);

  /// CLDR locale fr-CH.
  static const frCH = MoneyLocale._('fr-CH', 201);

  /// CLDR locale fr-CI.
  static const frCI = MoneyLocale._('fr-CI', 197);

  /// CLDR locale fr-CM.
  static const frCM = MoneyLocale._('fr-CM', 197);

  /// CLDR locale fr-DJ.
  static const frDJ = MoneyLocale._('fr-DJ', 202);

  /// CLDR locale fr-DZ.
  static const frDZ = MoneyLocale._('fr-DZ', 203);

  /// CLDR locale fr-FR.
  static const frFR = MoneyLocale._('fr-FR', 197);

  /// CLDR locale fr-GA.
  static const frGA = MoneyLocale._('fr-GA', 197);

  /// CLDR locale fr-GF.
  static const frGF = MoneyLocale._('fr-GF', 197);

  /// CLDR locale fr-GN.
  static const frGN = MoneyLocale._('fr-GN', 204);

  /// CLDR locale fr-GP.
  static const frGP = MoneyLocale._('fr-GP', 197);

  /// CLDR locale fr-GQ.
  static const frGQ = MoneyLocale._('fr-GQ', 197);

  /// CLDR locale fr-HT.
  static const frHT = MoneyLocale._('fr-HT', 205);

  /// CLDR locale fr-KM.
  static const frKM = MoneyLocale._('fr-KM', 206);

  /// CLDR locale fr-LU.
  static const frLU = MoneyLocale._('fr-LU', 207);

  /// CLDR locale fr-MA.
  static const frMA = MoneyLocale._('fr-MA', 208);

  /// CLDR locale fr-MC.
  static const frMC = MoneyLocale._('fr-MC', 197);

  /// CLDR locale fr-MF.
  static const frMF = MoneyLocale._('fr-MF', 197);

  /// CLDR locale fr-MG.
  static const frMG = MoneyLocale._('fr-MG', 209);

  /// CLDR locale fr-ML.
  static const frML = MoneyLocale._('fr-ML', 197);

  /// CLDR locale fr-MQ.
  static const frMQ = MoneyLocale._('fr-MQ', 197);

  /// CLDR locale fr-MR.
  static const frMR = MoneyLocale._('fr-MR', 210);

  /// CLDR locale fr-MU.
  static const frMU = MoneyLocale._('fr-MU', 211);

  /// CLDR locale fr-NC.
  static const frNC = MoneyLocale._('fr-NC', 197);

  /// CLDR locale fr-NE.
  static const frNE = MoneyLocale._('fr-NE', 197);

  /// CLDR locale fr-PF.
  static const frPF = MoneyLocale._('fr-PF', 197);

  /// CLDR locale fr-PM.
  static const frPM = MoneyLocale._('fr-PM', 197);

  /// CLDR locale fr-RE.
  static const frRE = MoneyLocale._('fr-RE', 197);

  /// CLDR locale fr-RW.
  static const frRW = MoneyLocale._('fr-RW', 212);

  /// CLDR locale fr-SC.
  static const frSC = MoneyLocale._('fr-SC', 213);

  /// CLDR locale fr-SN.
  static const frSN = MoneyLocale._('fr-SN', 197);

  /// CLDR locale fr-SY.
  static const frSY = MoneyLocale._('fr-SY', 214);

  /// CLDR locale fr-TD.
  static const frTD = MoneyLocale._('fr-TD', 197);

  /// CLDR locale fr-TG.
  static const frTG = MoneyLocale._('fr-TG', 197);

  /// CLDR locale fr-TN.
  static const frTN = MoneyLocale._('fr-TN', 215);

  /// CLDR locale fr-VU.
  static const frVU = MoneyLocale._('fr-VU', 216);

  /// CLDR locale fr-WF.
  static const frWF = MoneyLocale._('fr-WF', 197);

  /// CLDR locale fr-YT.
  static const frYT = MoneyLocale._('fr-YT', 197);

  /// CLDR locale frr.
  static const frr = MoneyLocale._('frr', 22);

  /// CLDR locale frr-DE.
  static const frrDE = MoneyLocale._('frr-DE', 22);

  /// CLDR locale fur.
  static const fur = MoneyLocale._('fur', 217);

  /// CLDR locale fur-IT.
  static const furIT = MoneyLocale._('fur-IT', 217);

  /// CLDR locale fy.
  static const fy = MoneyLocale._('fy', 218);

  /// CLDR locale fy-NL.
  static const fyNL = MoneyLocale._('fy-NL', 218);

  /// CLDR locale ga.
  static const ga = MoneyLocale._('ga', 219);

  /// CLDR locale ga-GB.
  static const gaGB = MoneyLocale._('ga-GB', 219);

  /// CLDR locale ga-IE.
  static const gaIE = MoneyLocale._('ga-IE', 219);

  /// CLDR locale gaa.
  static const gaa = MoneyLocale._('gaa', 220);

  /// CLDR locale gaa-GH.
  static const gaaGH = MoneyLocale._('gaa-GH', 220);

  /// CLDR locale gd.
  static const gd = MoneyLocale._('gd', 221);

  /// CLDR locale gd-GB.
  static const gdGB = MoneyLocale._('gd-GB', 221);

  /// CLDR locale gez.
  static const gez = MoneyLocale._('gez', 22);

  /// CLDR locale gez-ER.
  static const gezER = MoneyLocale._('gez-ER', 51);

  /// CLDR locale gez-ET.
  static const gezET = MoneyLocale._('gez-ET', 22);

  /// CLDR locale gl.
  static const gl = MoneyLocale._('gl', 222);

  /// CLDR locale gl-ES.
  static const glES = MoneyLocale._('gl-ES', 222);

  /// CLDR locale gn.
  static const gn = MoneyLocale._('gn', 223);

  /// CLDR locale gn-PY.
  static const gnPY = MoneyLocale._('gn-PY', 223);

  /// CLDR locale gsw.
  static const gsw = MoneyLocale._('gsw', 224);

  /// CLDR locale gsw-CH.
  static const gswCH = MoneyLocale._('gsw-CH', 224);

  /// CLDR locale gsw-FR.
  static const gswFR = MoneyLocale._('gsw-FR', 224);

  /// CLDR locale gsw-LI.
  static const gswLI = MoneyLocale._('gsw-LI', 224);

  /// CLDR locale gu.
  static const gu = MoneyLocale._('gu', 225);

  /// CLDR locale gu-IN.
  static const guIN = MoneyLocale._('gu-IN', 225);

  /// CLDR locale guz.
  static const guz = MoneyLocale._('guz', 67);

  /// CLDR locale guz-KE.
  static const guzKE = MoneyLocale._('guz-KE', 67);

  /// CLDR locale gv.
  static const gv = MoneyLocale._('gv', 226);

  /// CLDR locale gv-IM.
  static const gvIM = MoneyLocale._('gv-IM', 226);

  /// CLDR locale ha.
  static const ha = MoneyLocale._('ha', 227);

  /// CLDR locale ha-Arab.
  static const haArab = MoneyLocale._('ha-Arab', 228);

  /// CLDR locale ha-Arab-NG.
  static const haArabNG = MoneyLocale._('ha-Arab-NG', 228);

  /// CLDR locale ha-Arab-SD.
  static const haArabSD = MoneyLocale._('ha-Arab-SD', 228);

  /// CLDR locale ha-GH.
  static const haGH = MoneyLocale._('ha-GH', 229);

  /// CLDR locale ha-NE.
  static const haNE = MoneyLocale._('ha-NE', 227);

  /// CLDR locale ha-NG.
  static const haNG = MoneyLocale._('ha-NG', 227);

  /// CLDR locale haw.
  static const haw = MoneyLocale._('haw', 230);

  /// CLDR locale haw-US.
  static const hawUS = MoneyLocale._('haw-US', 230);

  /// CLDR locale he.
  static const he = MoneyLocale._('he', 231);

  /// CLDR locale he-IL.
  static const heIL = MoneyLocale._('he-IL', 231);

  /// CLDR locale hi.
  static const hi = MoneyLocale._('hi', 232);

  /// CLDR locale hi-IN.
  static const hiIN = MoneyLocale._('hi-IN', 232);

  /// CLDR locale hi-Latn.
  static const hiLatn = MoneyLocale._('hi-Latn', 233);

  /// CLDR locale hi-Latn-IN.
  static const hiLatnIN = MoneyLocale._('hi-Latn-IN', 233);

  /// CLDR locale hnj.
  static const hnj = MoneyLocale._('hnj', 234);

  /// CLDR locale hnj-Hmnp.
  static const hnjHmnp = MoneyLocale._('hnj-Hmnp', 234);

  /// CLDR locale hnj-Hmnp-US.
  static const hnjHmnpUS = MoneyLocale._('hnj-Hmnp-US', 234);

  /// CLDR locale hr.
  static const hr = MoneyLocale._('hr', 235);

  /// CLDR locale hr-BA.
  static const hrBA = MoneyLocale._('hr-BA', 236);

  /// CLDR locale hr-HR.
  static const hrHR = MoneyLocale._('hr-HR', 235);

  /// CLDR locale hsb.
  static const hsb = MoneyLocale._('hsb', 75);

  /// CLDR locale hsb-DE.
  static const hsbDE = MoneyLocale._('hsb-DE', 75);

  /// CLDR locale ht.
  static const ht = MoneyLocale._('ht', 237);

  /// CLDR locale ht-HT.
  static const htHT = MoneyLocale._('ht-HT', 237);

  /// CLDR locale hu.
  static const hu = MoneyLocale._('hu', 238);

  /// CLDR locale hu-HU.
  static const huHU = MoneyLocale._('hu-HU', 238);

  /// CLDR locale hy.
  static const hy = MoneyLocale._('hy', 239);

  /// CLDR locale hy-AM.
  static const hyAM = MoneyLocale._('hy-AM', 239);

  /// CLDR locale ia.
  static const ia = MoneyLocale._('ia', 240);

  /// CLDR locale ia-001.
  static const ia001 = MoneyLocale._('ia-001', 240);

  /// CLDR locale id.
  static const id = MoneyLocale._('id', 241);

  /// CLDR locale id-ID.
  static const idID = MoneyLocale._('id-ID', 241);

  /// CLDR locale ie.
  static const ie = MoneyLocale._('ie', 242);

  /// CLDR locale ie-EE.
  static const ieEE = MoneyLocale._('ie-EE', 242);

  /// CLDR locale ig.
  static const ig = MoneyLocale._('ig', 243);

  /// CLDR locale ig-NG.
  static const igNG = MoneyLocale._('ig-NG', 243);

  /// CLDR locale ii.
  static const ii = MoneyLocale._('ii', 244);

  /// CLDR locale ii-CN.
  static const iiCN = MoneyLocale._('ii-CN', 244);

  /// CLDR locale io.
  static const io = MoneyLocale._('io', 22);

  /// CLDR locale io-001.
  static const io001 = MoneyLocale._('io-001', 22);

  /// CLDR locale is.
  static const isLocale = MoneyLocale._('is', 245);

  /// CLDR locale is-IS.
  static const isIS = MoneyLocale._('is-IS', 245);

  /// CLDR locale it.
  static const it = MoneyLocale._('it', 246);

  /// CLDR locale it-CH.
  static const itCH = MoneyLocale._('it-CH', 247);

  /// CLDR locale it-IT.
  static const itIT = MoneyLocale._('it-IT', 246);

  /// CLDR locale it-SM.
  static const itSM = MoneyLocale._('it-SM', 246);

  /// CLDR locale it-VA.
  static const itVA = MoneyLocale._('it-VA', 246);

  /// CLDR locale iu.
  static const iu = MoneyLocale._('iu', 22);

  /// CLDR locale iu-CA.
  static const iuCA = MoneyLocale._('iu-CA', 22);

  /// CLDR locale iu-Latn.
  static const iuLatn = MoneyLocale._('iu-Latn', 22);

  /// CLDR locale iu-Latn-CA.
  static const iuLatnCA = MoneyLocale._('iu-Latn-CA', 22);

  /// CLDR locale ja.
  static const ja = MoneyLocale._('ja', 248);

  /// CLDR locale ja-JP.
  static const jaJP = MoneyLocale._('ja-JP', 248);

  /// CLDR locale jbo.
  static const jbo = MoneyLocale._('jbo', 22);

  /// CLDR locale jbo-001.
  static const jbo001 = MoneyLocale._('jbo-001', 22);

  /// CLDR locale jgo.
  static const jgo = MoneyLocale._('jgo', 217);

  /// CLDR locale jgo-CM.
  static const jgoCM = MoneyLocale._('jgo-CM', 217);

  /// CLDR locale jmc.
  static const jmc = MoneyLocale._('jmc', 249);

  /// CLDR locale jmc-TZ.
  static const jmcTZ = MoneyLocale._('jmc-TZ', 249);

  /// CLDR locale jv.
  static const jv = MoneyLocale._('jv', 250);

  /// CLDR locale jv-ID.
  static const jvID = MoneyLocale._('jv-ID', 250);

  /// CLDR locale ka.
  static const ka = MoneyLocale._('ka', 251);

  /// CLDR locale ka-GE.
  static const kaGE = MoneyLocale._('ka-GE', 251);

  /// CLDR locale kaa.
  static const kaa = MoneyLocale._('kaa', 22);

  /// CLDR locale kaa-Cyrl.
  static const kaaCyrl = MoneyLocale._('kaa-Cyrl', 22);

  /// CLDR locale kaa-Cyrl-UZ.
  static const kaaCyrlUZ = MoneyLocale._('kaa-Cyrl-UZ', 22);

  /// CLDR locale kaa-Latn.
  static const kaaLatn = MoneyLocale._('kaa-Latn', 22);

  /// CLDR locale kaa-Latn-UZ.
  static const kaaLatnUZ = MoneyLocale._('kaa-Latn-UZ', 22);

  /// CLDR locale kab.
  static const kab = MoneyLocale._('kab', 252);

  /// CLDR locale kab-DZ.
  static const kabDZ = MoneyLocale._('kab-DZ', 252);

  /// CLDR locale kaj.
  static const kaj = MoneyLocale._('kaj', 10);

  /// CLDR locale kaj-NG.
  static const kajNG = MoneyLocale._('kaj-NG', 10);

  /// CLDR locale kam.
  static const kam = MoneyLocale._('kam', 67);

  /// CLDR locale kam-KE.
  static const kamKE = MoneyLocale._('kam-KE', 67);

  /// CLDR locale kcg.
  static const kcg = MoneyLocale._('kcg', 10);

  /// CLDR locale kcg-NG.
  static const kcgNG = MoneyLocale._('kcg-NG', 10);

  /// CLDR locale kde.
  static const kde = MoneyLocale._('kde', 253);

  /// CLDR locale kde-TZ.
  static const kdeTZ = MoneyLocale._('kde-TZ', 253);

  /// CLDR locale kea.
  static const kea = MoneyLocale._('kea', 254);

  /// CLDR locale kea-CV.
  static const keaCV = MoneyLocale._('kea-CV', 254);

  /// CLDR locale kek.
  static const kek = MoneyLocale._('kek', 22);

  /// CLDR locale kek-GT.
  static const kekGT = MoneyLocale._('kek-GT', 22);

  /// CLDR locale ken.
  static const ken = MoneyLocale._('ken', 22);

  /// CLDR locale ken-CM.
  static const kenCM = MoneyLocale._('ken-CM', 22);

  /// CLDR locale kgp.
  static const kgp = MoneyLocale._('kgp', 255);

  /// CLDR locale kgp-BR.
  static const kgpBR = MoneyLocale._('kgp-BR', 255);

  /// CLDR locale khq.
  static const khq = MoneyLocale._('khq', 73);

  /// CLDR locale khq-ML.
  static const khqML = MoneyLocale._('khq-ML', 73);

  /// CLDR locale ki.
  static const ki = MoneyLocale._('ki', 67);

  /// CLDR locale ki-KE.
  static const kiKE = MoneyLocale._('ki-KE', 67);

  /// CLDR locale kk.
  static const kk = MoneyLocale._('kk', 256);

  /// CLDR locale kk-Arab.
  static const kkArab = MoneyLocale._('kk-Arab', 257);

  /// CLDR locale kk-Arab-CN.
  static const kkArabCN = MoneyLocale._('kk-Arab-CN', 257);

  /// CLDR locale kk-Cyrl.
  static const kkCyrl = MoneyLocale._('kk-Cyrl', 256);

  /// CLDR locale kk-Cyrl-KZ.
  static const kkCyrlKZ = MoneyLocale._('kk-Cyrl-KZ', 256);

  /// CLDR locale kk-KZ.
  static const kkKZ = MoneyLocale._('kk-KZ', 256);

  /// CLDR locale kkj.
  static const kkj = MoneyLocale._('kkj', 217);

  /// CLDR locale kkj-CM.
  static const kkjCM = MoneyLocale._('kkj-CM', 217);

  /// CLDR locale kl.
  static const kl = MoneyLocale._('kl', 258);

  /// CLDR locale kl-GL.
  static const klGL = MoneyLocale._('kl-GL', 258);

  /// CLDR locale kln.
  static const kln = MoneyLocale._('kln', 67);

  /// CLDR locale kln-KE.
  static const klnKE = MoneyLocale._('kln-KE', 67);

  /// CLDR locale km.
  static const km = MoneyLocale._('km', 259);

  /// CLDR locale km-KH.
  static const kmKH = MoneyLocale._('km-KH', 259);

  /// CLDR locale kn.
  static const kn = MoneyLocale._('kn', 260);

  /// CLDR locale kn-IN.
  static const knIN = MoneyLocale._('kn-IN', 260);

  /// CLDR locale ko.
  static const ko = MoneyLocale._('ko', 261);

  /// CLDR locale ko-CN.
  static const koCN = MoneyLocale._('ko-CN', 261);

  /// CLDR locale ko-KP.
  static const koKP = MoneyLocale._('ko-KP', 261);

  /// CLDR locale ko-KR.
  static const koKR = MoneyLocale._('ko-KR', 261);

  /// CLDR locale kok.
  static const kok = MoneyLocale._('kok', 262);

  /// CLDR locale kok-Deva.
  static const kokDeva = MoneyLocale._('kok-Deva', 262);

  /// CLDR locale kok-Deva-IN.
  static const kokDevaIN = MoneyLocale._('kok-Deva-IN', 262);

  /// CLDR locale kok-Latn.
  static const kokLatn = MoneyLocale._('kok-Latn', 263);

  /// CLDR locale kok-Latn-IN.
  static const kokLatnIN = MoneyLocale._('kok-Latn-IN', 263);

  /// CLDR locale kpe.
  static const kpe = MoneyLocale._('kpe', 264);

  /// CLDR locale kpe-GN.
  static const kpeGN = MoneyLocale._('kpe-GN', 265);

  /// CLDR locale kpe-LR.
  static const kpeLR = MoneyLocale._('kpe-LR', 264);

  /// CLDR locale ks.
  static const ks = MoneyLocale._('ks', 266);

  /// CLDR locale ks-Arab.
  static const ksArab = MoneyLocale._('ks-Arab', 266);

  /// CLDR locale ks-Arab-IN.
  static const ksArabIN = MoneyLocale._('ks-Arab-IN', 266);

  /// CLDR locale ks-Deva.
  static const ksDeva = MoneyLocale._('ks-Deva', 54);

  /// CLDR locale ks-Deva-IN.
  static const ksDevaIN = MoneyLocale._('ks-Deva-IN', 54);

  /// CLDR locale ksb.
  static const ksb = MoneyLocale._('ksb', 34);

  /// CLDR locale ksb-TZ.
  static const ksbTZ = MoneyLocale._('ksb-TZ', 34);

  /// CLDR locale ksf.
  static const ksf = MoneyLocale._('ksf', 31);

  /// CLDR locale ksf-CM.
  static const ksfCM = MoneyLocale._('ksf-CM', 31);

  /// CLDR locale ksh.
  static const ksh = MoneyLocale._('ksh', 267);

  /// CLDR locale ksh-DE.
  static const kshDE = MoneyLocale._('ksh-DE', 267);

  /// CLDR locale ku.
  static const ku = MoneyLocale._('ku', 268);

  /// CLDR locale ku-Arab.
  static const kuArab = MoneyLocale._('ku-Arab', 22);

  /// CLDR locale ku-Arab-IQ.
  static const kuArabIQ = MoneyLocale._('ku-Arab-IQ', 22);

  /// CLDR locale ku-Arab-IR.
  static const kuArabIR = MoneyLocale._('ku-Arab-IR', 22);

  /// CLDR locale ku-Latn.
  static const kuLatn = MoneyLocale._('ku-Latn', 268);

  /// CLDR locale ku-Latn-IQ.
  static const kuLatnIQ = MoneyLocale._('ku-Latn-IQ', 268);

  /// CLDR locale ku-Latn-SY.
  static const kuLatnSY = MoneyLocale._('ku-Latn-SY', 268);

  /// CLDR locale ku-Latn-TR.
  static const kuLatnTR = MoneyLocale._('ku-Latn-TR', 268);

  /// CLDR locale ku-TR.
  static const kuTR = MoneyLocale._('ku-TR', 268);

  /// CLDR locale kw.
  static const kw = MoneyLocale._('kw', 226);

  /// CLDR locale kw-GB.
  static const kwGB = MoneyLocale._('kw-GB', 226);

  /// CLDR locale kxv.
  static const kxv = MoneyLocale._('kxv', 269);

  /// CLDR locale kxv-Deva.
  static const kxvDeva = MoneyLocale._('kxv-Deva', 270);

  /// CLDR locale kxv-Deva-IN.
  static const kxvDevaIN = MoneyLocale._('kxv-Deva-IN', 270);

  /// CLDR locale kxv-Latn.
  static const kxvLatn = MoneyLocale._('kxv-Latn', 269);

  /// CLDR locale kxv-Latn-IN.
  static const kxvLatnIN = MoneyLocale._('kxv-Latn-IN', 269);

  /// CLDR locale kxv-Orya.
  static const kxvOrya = MoneyLocale._('kxv-Orya', 271);

  /// CLDR locale kxv-Orya-IN.
  static const kxvOryaIN = MoneyLocale._('kxv-Orya-IN', 271);

  /// CLDR locale kxv-Telu.
  static const kxvTelu = MoneyLocale._('kxv-Telu', 272);

  /// CLDR locale kxv-Telu-IN.
  static const kxvTeluIN = MoneyLocale._('kxv-Telu-IN', 272);

  /// CLDR locale ky.
  static const ky = MoneyLocale._('ky', 273);

  /// CLDR locale ky-KG.
  static const kyKG = MoneyLocale._('ky-KG', 273);

  /// CLDR locale la.
  static const la = MoneyLocale._('la', 22);

  /// CLDR locale la-VA.
  static const laVA = MoneyLocale._('la-VA', 22);

  /// CLDR locale lag.
  static const lag = MoneyLocale._('lag', 274);

  /// CLDR locale lag-TZ.
  static const lagTZ = MoneyLocale._('lag-TZ', 274);

  /// CLDR locale lb.
  static const lb = MoneyLocale._('lb', 275);

  /// CLDR locale lb-LU.
  static const lbLU = MoneyLocale._('lb-LU', 275);

  /// CLDR locale lg.
  static const lg = MoneyLocale._('lg', 276);

  /// CLDR locale lg-UG.
  static const lgUG = MoneyLocale._('lg-UG', 276);

  /// CLDR locale lij.
  static const lij = MoneyLocale._('lij', 277);

  /// CLDR locale lij-IT.
  static const lijIT = MoneyLocale._('lij-IT', 277);

  /// CLDR locale lkt.
  static const lkt = MoneyLocale._('lkt', 54);

  /// CLDR locale lkt-US.
  static const lktUS = MoneyLocale._('lkt-US', 54);

  /// CLDR locale lld.
  static const lld = MoneyLocale._('lld', 278);

  /// CLDR locale lld-IT.
  static const lldIT = MoneyLocale._('lld-IT', 278);

  /// CLDR locale lmo.
  static const lmo = MoneyLocale._('lmo', 279);

  /// CLDR locale lmo-IT.
  static const lmoIT = MoneyLocale._('lmo-IT', 279);

  /// CLDR locale ln.
  static const ln = MoneyLocale._('ln', 280);

  /// CLDR locale ln-AO.
  static const lnAO = MoneyLocale._('ln-AO', 281);

  /// CLDR locale ln-CD.
  static const lnCD = MoneyLocale._('ln-CD', 280);

  /// CLDR locale ln-CF.
  static const lnCF = MoneyLocale._('ln-CF', 280);

  /// CLDR locale ln-CG.
  static const lnCG = MoneyLocale._('ln-CG', 280);

  /// CLDR locale lo.
  static const lo = MoneyLocale._('lo', 282);

  /// CLDR locale lo-LA.
  static const loLA = MoneyLocale._('lo-LA', 282);

  /// CLDR locale lrc.
  static const lrc = MoneyLocale._('lrc', 283);

  /// CLDR locale lrc-IQ.
  static const lrcIQ = MoneyLocale._('lrc-IQ', 283);

  /// CLDR locale lrc-IR.
  static const lrcIR = MoneyLocale._('lrc-IR', 283);

  /// CLDR locale lt.
  static const lt = MoneyLocale._('lt', 284);

  /// CLDR locale lt-LT.
  static const ltLT = MoneyLocale._('lt-LT', 284);

  /// CLDR locale ltg.
  static const ltg = MoneyLocale._('ltg', 22);

  /// CLDR locale ltg-LV.
  static const ltgLV = MoneyLocale._('ltg-LV', 22);

  /// CLDR locale lu.
  static const lu = MoneyLocale._('lu', 285);

  /// CLDR locale lu-CD.
  static const luCD = MoneyLocale._('lu-CD', 285);

  /// CLDR locale luo.
  static const luo = MoneyLocale._('luo', 286);

  /// CLDR locale luo-KE.
  static const luoKE = MoneyLocale._('luo-KE', 286);

  /// CLDR locale luy.
  static const luy = MoneyLocale._('luy', 287);

  /// CLDR locale luy-KE.
  static const luyKE = MoneyLocale._('luy-KE', 287);

  /// CLDR locale lv.
  static const lv = MoneyLocale._('lv', 288);

  /// CLDR locale lv-LV.
  static const lvLV = MoneyLocale._('lv-LV', 288);

  /// CLDR locale lzz.
  static const lzz = MoneyLocale._('lzz', 22);

  /// CLDR locale lzz-TR.
  static const lzzTR = MoneyLocale._('lzz-TR', 22);

  /// CLDR locale mai.
  static const mai = MoneyLocale._('mai', 289);

  /// CLDR locale mai-IN.
  static const maiIN = MoneyLocale._('mai-IN', 289);

  /// CLDR locale mas.
  static const mas = MoneyLocale._('mas', 67);

  /// CLDR locale mas-KE.
  static const masKE = MoneyLocale._('mas-KE', 67);

  /// CLDR locale mas-TZ.
  static const masTZ = MoneyLocale._('mas-TZ', 290);

  /// CLDR locale mdf.
  static const mdf = MoneyLocale._('mdf', 291);

  /// CLDR locale mdf-RU.
  static const mdfRU = MoneyLocale._('mdf-RU', 291);

  /// CLDR locale mer.
  static const mer = MoneyLocale._('mer', 67);

  /// CLDR locale mer-KE.
  static const merKE = MoneyLocale._('mer-KE', 67);

  /// CLDR locale mfe.
  static const mfe = MoneyLocale._('mfe', 292);

  /// CLDR locale mfe-MU.
  static const mfeMU = MoneyLocale._('mfe-MU', 292);

  /// CLDR locale mg.
  static const mg = MoneyLocale._('mg', 293);

  /// CLDR locale mg-MG.
  static const mgMG = MoneyLocale._('mg-MG', 293);

  /// CLDR locale mgh.
  static const mgh = MoneyLocale._('mgh', 294);

  /// CLDR locale mgh-MZ.
  static const mghMZ = MoneyLocale._('mgh-MZ', 294);

  /// CLDR locale mgo.
  static const mgo = MoneyLocale._('mgo', 22);

  /// CLDR locale mgo-CM.
  static const mgoCM = MoneyLocale._('mgo-CM', 22);

  /// CLDR locale mhn.
  static const mhn = MoneyLocale._('mhn', 22);

  /// CLDR locale mhn-IT.
  static const mhnIT = MoneyLocale._('mhn-IT', 22);

  /// CLDR locale mi.
  static const mi = MoneyLocale._('mi', 295);

  /// CLDR locale mi-NZ.
  static const miNZ = MoneyLocale._('mi-NZ', 295);

  /// CLDR locale mic.
  static const mic = MoneyLocale._('mic', 22);

  /// CLDR locale mic-CA.
  static const micCA = MoneyLocale._('mic-CA', 22);

  /// CLDR locale mk.
  static const mk = MoneyLocale._('mk', 296);

  /// CLDR locale mk-MK.
  static const mkMK = MoneyLocale._('mk-MK', 296);

  /// CLDR locale ml.
  static const ml = MoneyLocale._('ml', 297);

  /// CLDR locale ml-IN.
  static const mlIN = MoneyLocale._('ml-IN', 297);

  /// CLDR locale mn.
  static const mn = MoneyLocale._('mn', 298);

  /// CLDR locale mn-MN.
  static const mnMN = MoneyLocale._('mn-MN', 298);

  /// CLDR locale mn-Mong.
  static const mnMong = MoneyLocale._('mn-Mong', 299);

  /// CLDR locale mn-Mong-CN.
  static const mnMongCN = MoneyLocale._('mn-Mong-CN', 299);

  /// CLDR locale mn-Mong-MN.
  static const mnMongMN = MoneyLocale._('mn-Mong-MN', 300);

  /// CLDR locale mni.
  static const mni = MoneyLocale._('mni', 301);

  /// CLDR locale mni-Beng.
  static const mniBeng = MoneyLocale._('mni-Beng', 301);

  /// CLDR locale mni-Beng-IN.
  static const mniBengIN = MoneyLocale._('mni-Beng-IN', 301);

  /// CLDR locale mni-Mtei.
  static const mniMtei = MoneyLocale._('mni-Mtei', 302);

  /// CLDR locale mni-Mtei-IN.
  static const mniMteiIN = MoneyLocale._('mni-Mtei-IN', 302);

  /// CLDR locale moh.
  static const moh = MoneyLocale._('moh', 22);

  /// CLDR locale moh-CA.
  static const mohCA = MoneyLocale._('moh-CA', 22);

  /// CLDR locale mr.
  static const mr = MoneyLocale._('mr', 303);

  /// CLDR locale mr-IN.
  static const mrIN = MoneyLocale._('mr-IN', 303);

  /// CLDR locale ms.
  static const ms = MoneyLocale._('ms', 304);

  /// CLDR locale ms-Arab.
  static const msArab = MoneyLocale._('ms-Arab', 121);

  /// CLDR locale ms-Arab-BN.
  static const msArabBN = MoneyLocale._('ms-Arab-BN', 305);

  /// CLDR locale ms-Arab-MY.
  static const msArabMY = MoneyLocale._('ms-Arab-MY', 121);

  /// CLDR locale ms-BN.
  static const msBN = MoneyLocale._('ms-BN', 306);

  /// CLDR locale ms-ID.
  static const msID = MoneyLocale._('ms-ID', 307);

  /// CLDR locale ms-MY.
  static const msMY = MoneyLocale._('ms-MY', 304);

  /// CLDR locale ms-SG.
  static const msSG = MoneyLocale._('ms-SG', 308);

  /// CLDR locale mt.
  static const mt = MoneyLocale._('mt', 309);

  /// CLDR locale mt-MT.
  static const mtMT = MoneyLocale._('mt-MT', 309);

  /// CLDR locale mua.
  static const mua = MoneyLocale._('mua', 310);

  /// CLDR locale mua-CM.
  static const muaCM = MoneyLocale._('mua-CM', 310);

  /// CLDR locale mus.
  static const mus = MoneyLocale._('mus', 54);

  /// CLDR locale mus-US.
  static const musUS = MoneyLocale._('mus-US', 54);

  /// CLDR locale mww.
  static const mww = MoneyLocale._('mww', 234);

  /// CLDR locale mww-Hmnp.
  static const mwwHmnp = MoneyLocale._('mww-Hmnp', 234);

  /// CLDR locale mww-Hmnp-US.
  static const mwwHmnpUS = MoneyLocale._('mww-Hmnp-US', 234);

  /// CLDR locale my.
  static const my = MoneyLocale._('my', 311);

  /// CLDR locale my-MM.
  static const myMM = MoneyLocale._('my-MM', 311);

  /// CLDR locale myv.
  static const myv = MoneyLocale._('myv', 22);

  /// CLDR locale myv-RU.
  static const myvRU = MoneyLocale._('myv-RU', 22);

  /// CLDR locale mzn.
  static const mzn = MoneyLocale._('mzn', 312);

  /// CLDR locale mzn-IR.
  static const mznIR = MoneyLocale._('mzn-IR', 312);

  /// CLDR locale naq.
  static const naq = MoneyLocale._('naq', 313);

  /// CLDR locale naq-NA.
  static const naqNA = MoneyLocale._('naq-NA', 313);

  /// CLDR locale nb.
  static const nb = MoneyLocale._('nb', 314);

  /// CLDR locale nb-NO.
  static const nbNO = MoneyLocale._('nb-NO', 314);

  /// CLDR locale nb-SJ.
  static const nbSJ = MoneyLocale._('nb-SJ', 314);

  /// CLDR locale nd.
  static const nd = MoneyLocale._('nd', 40);

  /// CLDR locale nd-ZW.
  static const ndZW = MoneyLocale._('nd-ZW', 40);

  /// CLDR locale nds.
  static const nds = MoneyLocale._('nds', 278);

  /// CLDR locale nds-DE.
  static const ndsDE = MoneyLocale._('nds-DE', 278);

  /// CLDR locale nds-NL.
  static const ndsNL = MoneyLocale._('nds-NL', 278);

  /// CLDR locale ne.
  static const ne = MoneyLocale._('ne', 315);

  /// CLDR locale ne-IN.
  static const neIN = MoneyLocale._('ne-IN', 315);

  /// CLDR locale ne-NP.
  static const neNP = MoneyLocale._('ne-NP', 315);

  /// CLDR locale nl.
  static const nl = MoneyLocale._('nl', 316);

  /// CLDR locale nl-AW.
  static const nlAW = MoneyLocale._('nl-AW', 317);

  /// CLDR locale nl-BE.
  static const nlBE = MoneyLocale._('nl-BE', 316);

  /// CLDR locale nl-BQ.
  static const nlBQ = MoneyLocale._('nl-BQ', 318);

  /// CLDR locale nl-CW.
  static const nlCW = MoneyLocale._('nl-CW', 319);

  /// CLDR locale nl-NL.
  static const nlNL = MoneyLocale._('nl-NL', 316);

  /// CLDR locale nl-SR.
  static const nlSR = MoneyLocale._('nl-SR', 320);

  /// CLDR locale nl-SX.
  static const nlSX = MoneyLocale._('nl-SX', 319);

  /// CLDR locale nmg.
  static const nmg = MoneyLocale._('nmg', 31);

  /// CLDR locale nmg-CM.
  static const nmgCM = MoneyLocale._('nmg-CM', 31);

  /// CLDR locale nn.
  static const nn = MoneyLocale._('nn', 321);

  /// CLDR locale nn-NO.
  static const nnNO = MoneyLocale._('nn-NO', 321);

  /// CLDR locale nnh.
  static const nnh = MoneyLocale._('nnh', 217);

  /// CLDR locale nnh-CM.
  static const nnhCM = MoneyLocale._('nnh-CM', 217);

  /// CLDR locale no.
  static const no = MoneyLocale._('no', 314);

  /// CLDR locale nqo.
  static const nqo = MoneyLocale._('nqo', 322);

  /// CLDR locale nqo-GN.
  static const nqoGN = MoneyLocale._('nqo-GN', 322);

  /// CLDR locale nr.
  static const nr = MoneyLocale._('nr', 323);

  /// CLDR locale nr-ZA.
  static const nrZA = MoneyLocale._('nr-ZA', 323);

  /// CLDR locale nso.
  static const nso = MoneyLocale._('nso', 324);

  /// CLDR locale nso-ZA.
  static const nsoZA = MoneyLocale._('nso-ZA', 324);

  /// CLDR locale nus.
  static const nus = MoneyLocale._('nus', 325);

  /// CLDR locale nus-SS.
  static const nusSS = MoneyLocale._('nus-SS', 325);

  /// CLDR locale nv.
  static const nv = MoneyLocale._('nv', 22);

  /// CLDR locale nv-US.
  static const nvUS = MoneyLocale._('nv-US', 22);

  /// CLDR locale ny.
  static const ny = MoneyLocale._('ny', 22);

  /// CLDR locale ny-MW.
  static const nyMW = MoneyLocale._('ny-MW', 22);

  /// CLDR locale nyn.
  static const nyn = MoneyLocale._('nyn', 58);

  /// CLDR locale nyn-UG.
  static const nynUG = MoneyLocale._('nyn-UG', 58);

  /// CLDR locale oc.
  static const oc = MoneyLocale._('oc', 326);

  /// CLDR locale oc-ES.
  static const ocES = MoneyLocale._('oc-ES', 327);

  /// CLDR locale oc-FR.
  static const ocFR = MoneyLocale._('oc-FR', 326);

  /// CLDR locale oka.
  static const oka = MoneyLocale._('oka', 22);

  /// CLDR locale oka-CA.
  static const okaCA = MoneyLocale._('oka-CA', 22);

  /// CLDR locale oka-US.
  static const okaUS = MoneyLocale._('oka-US', 22);

  /// CLDR locale om.
  static const om = MoneyLocale._('om', 328);

  /// CLDR locale om-ET.
  static const omET = MoneyLocale._('om-ET', 328);

  /// CLDR locale om-KE.
  static const omKE = MoneyLocale._('om-KE', 329);

  /// CLDR locale or.
  static const or = MoneyLocale._('or', 330);

  /// CLDR locale or-IN.
  static const orIN = MoneyLocale._('or-IN', 330);

  /// CLDR locale os.
  static const os = MoneyLocale._('os', 331);

  /// CLDR locale os-GE.
  static const osGE = MoneyLocale._('os-GE', 331);

  /// CLDR locale os-RU.
  static const osRU = MoneyLocale._('os-RU', 332);

  /// CLDR locale osa.
  static const osa = MoneyLocale._('osa', 54);

  /// CLDR locale osa-US.
  static const osaUS = MoneyLocale._('osa-US', 54);

  /// CLDR locale pa.
  static const pa = MoneyLocale._('pa', 333);

  /// CLDR locale pa-Arab.
  static const paArab = MoneyLocale._('pa-Arab', 334);

  /// CLDR locale pa-Arab-PK.
  static const paArabPK = MoneyLocale._('pa-Arab-PK', 334);

  /// CLDR locale pa-Guru.
  static const paGuru = MoneyLocale._('pa-Guru', 333);

  /// CLDR locale pa-Guru-IN.
  static const paGuruIN = MoneyLocale._('pa-Guru-IN', 333);

  /// CLDR locale pap.
  static const pap = MoneyLocale._('pap', 22);

  /// CLDR locale pap-AW.
  static const papAW = MoneyLocale._('pap-AW', 22);

  /// CLDR locale pap-CW.
  static const papCW = MoneyLocale._('pap-CW', 22);

  /// CLDR locale pcm.
  static const pcm = MoneyLocale._('pcm', 335);

  /// CLDR locale pcm-NG.
  static const pcmNG = MoneyLocale._('pcm-NG', 335);

  /// CLDR locale pi.
  static const pi = MoneyLocale._('pi', 22);

  /// CLDR locale pi-Latn.
  static const piLatn = MoneyLocale._('pi-Latn', 22);

  /// CLDR locale pi-Latn-GB.
  static const piLatnGB = MoneyLocale._('pi-Latn-GB', 22);

  /// CLDR locale pis.
  static const pis = MoneyLocale._('pis', 336);

  /// CLDR locale pis-SB.
  static const pisSB = MoneyLocale._('pis-SB', 336);

  /// CLDR locale pl.
  static const pl = MoneyLocale._('pl', 337);

  /// CLDR locale pl-PL.
  static const plPL = MoneyLocale._('pl-PL', 337);

  /// CLDR locale pms.
  static const pms = MoneyLocale._('pms', 278);

  /// CLDR locale pms-IT.
  static const pmsIT = MoneyLocale._('pms-IT', 278);

  /// CLDR locale prg.
  static const prg = MoneyLocale._('prg', 31);

  /// CLDR locale prg-PL.
  static const prgPL = MoneyLocale._('prg-PL', 31);

  /// CLDR locale ps.
  static const ps = MoneyLocale._('ps', 338);

  /// CLDR locale ps-AF.
  static const psAF = MoneyLocale._('ps-AF', 338);

  /// CLDR locale ps-PK.
  static const psPK = MoneyLocale._('ps-PK', 339);

  /// CLDR locale pt.
  static const pt = MoneyLocale._('pt', 340);

  /// CLDR locale pt-AO.
  static const ptAO = MoneyLocale._('pt-AO', 341);

  /// CLDR locale pt-BR.
  static const ptBR = MoneyLocale._('pt-BR', 340);

  /// CLDR locale pt-CH.
  static const ptCH = MoneyLocale._('pt-CH', 342);

  /// CLDR locale pt-CV.
  static const ptCV = MoneyLocale._('pt-CV', 343);

  /// CLDR locale pt-GQ.
  static const ptGQ = MoneyLocale._('pt-GQ', 342);

  /// CLDR locale pt-GW.
  static const ptGW = MoneyLocale._('pt-GW', 342);

  /// CLDR locale pt-LU.
  static const ptLU = MoneyLocale._('pt-LU', 344);

  /// CLDR locale pt-MO.
  static const ptMO = MoneyLocale._('pt-MO', 345);

  /// CLDR locale pt-MZ.
  static const ptMZ = MoneyLocale._('pt-MZ', 346);

  /// CLDR locale pt-PT.
  static const ptPT = MoneyLocale._('pt-PT', 342);

  /// CLDR locale pt-ST.
  static const ptST = MoneyLocale._('pt-ST', 347);

  /// CLDR locale pt-TL.
  static const ptTL = MoneyLocale._('pt-TL', 342);

  /// CLDR locale qu.
  static const qu = MoneyLocale._('qu', 348);

  /// CLDR locale qu-BO.
  static const quBO = MoneyLocale._('qu-BO', 349);

  /// CLDR locale qu-EC.
  static const quEC = MoneyLocale._('qu-EC', 350);

  /// CLDR locale qu-PE.
  static const quPE = MoneyLocale._('qu-PE', 348);

  /// CLDR locale quc.
  static const quc = MoneyLocale._('quc', 351);

  /// CLDR locale quc-GT.
  static const qucGT = MoneyLocale._('quc-GT', 351);

  /// CLDR locale raj.
  static const raj = MoneyLocale._('raj', 36);

  /// CLDR locale raj-IN.
  static const rajIN = MoneyLocale._('raj-IN', 36);

  /// CLDR locale rhg.
  static const rhg = MoneyLocale._('rhg', 22);

  /// CLDR locale rhg-Rohg.
  static const rhgRohg = MoneyLocale._('rhg-Rohg', 22);

  /// CLDR locale rhg-Rohg-BD.
  static const rhgRohgBD = MoneyLocale._('rhg-Rohg-BD', 22);

  /// CLDR locale rhg-Rohg-MM.
  static const rhgRohgMM = MoneyLocale._('rhg-Rohg-MM', 22);

  /// CLDR locale rif.
  static const rif = MoneyLocale._('rif', 3);

  /// CLDR locale rif-MA.
  static const rifMA = MoneyLocale._('rif-MA', 3);

  /// CLDR locale rm.
  static const rm = MoneyLocale._('rm', 352);

  /// CLDR locale rm-CH.
  static const rmCH = MoneyLocale._('rm-CH', 352);

  /// CLDR locale rn.
  static const rn = MoneyLocale._('rn', 353);

  /// CLDR locale rn-BI.
  static const rnBI = MoneyLocale._('rn-BI', 353);

  /// CLDR locale ro.
  static const ro = MoneyLocale._('ro', 354);

  /// CLDR locale ro-MD.
  static const roMD = MoneyLocale._('ro-MD', 355);

  /// CLDR locale ro-RO.
  static const roRO = MoneyLocale._('ro-RO', 354);

  /// CLDR locale rof.
  static const rof = MoneyLocale._('rof', 249);

  /// CLDR locale rof-TZ.
  static const rofTZ = MoneyLocale._('rof-TZ', 249);

  /// CLDR locale ru.
  static const ru = MoneyLocale._('ru', 356);

  /// CLDR locale ru-BY.
  static const ruBY = MoneyLocale._('ru-BY', 357);

  /// CLDR locale ru-KG.
  static const ruKG = MoneyLocale._('ru-KG', 358);

  /// CLDR locale ru-KZ.
  static const ruKZ = MoneyLocale._('ru-KZ', 359);

  /// CLDR locale ru-MD.
  static const ruMD = MoneyLocale._('ru-MD', 360);

  /// CLDR locale ru-RU.
  static const ruRU = MoneyLocale._('ru-RU', 356);

  /// CLDR locale ru-UA.
  static const ruUA = MoneyLocale._('ru-UA', 361);

  /// CLDR locale rw.
  static const rw = MoneyLocale._('rw', 362);

  /// CLDR locale rw-RW.
  static const rwRW = MoneyLocale._('rw-RW', 362);

  /// CLDR locale rwk.
  static const rwk = MoneyLocale._('rwk', 34);

  /// CLDR locale rwk-TZ.
  static const rwkTZ = MoneyLocale._('rwk-TZ', 34);

  /// CLDR locale sa.
  static const sa = MoneyLocale._('sa', 363);

  /// CLDR locale sa-IN.
  static const saIN = MoneyLocale._('sa-IN', 363);

  /// CLDR locale sah.
  static const sah = MoneyLocale._('sah', 364);

  /// CLDR locale sah-RU.
  static const sahRU = MoneyLocale._('sah-RU', 364);

  /// CLDR locale saq.
  static const saq = MoneyLocale._('saq', 67);

  /// CLDR locale saq-KE.
  static const saqKE = MoneyLocale._('saq-KE', 67);

  /// CLDR locale sat.
  static const sat = MoneyLocale._('sat', 365);

  /// CLDR locale sat-Deva.
  static const satDeva = MoneyLocale._('sat-Deva', 36);

  /// CLDR locale sat-Deva-IN.
  static const satDevaIN = MoneyLocale._('sat-Deva-IN', 36);

  /// CLDR locale sat-Olck.
  static const satOlck = MoneyLocale._('sat-Olck', 365);

  /// CLDR locale sat-Olck-IN.
  static const satOlckIN = MoneyLocale._('sat-Olck-IN', 365);

  /// CLDR locale sbp.
  static const sbp = MoneyLocale._('sbp', 34);

  /// CLDR locale sbp-TZ.
  static const sbpTZ = MoneyLocale._('sbp-TZ', 34);

  /// CLDR locale sc.
  static const sc = MoneyLocale._('sc', 366);

  /// CLDR locale sc-IT.
  static const scIT = MoneyLocale._('sc-IT', 366);

  /// CLDR locale scn.
  static const scn = MoneyLocale._('scn', 217);

  /// CLDR locale scn-IT.
  static const scnIT = MoneyLocale._('scn-IT', 217);

  /// CLDR locale sd.
  static const sd = MoneyLocale._('sd', 367);

  /// CLDR locale sd-Arab.
  static const sdArab = MoneyLocale._('sd-Arab', 367);

  /// CLDR locale sd-Arab-PK.
  static const sdArabPK = MoneyLocale._('sd-Arab-PK', 367);

  /// CLDR locale sd-Deva.
  static const sdDeva = MoneyLocale._('sd-Deva', 368);

  /// CLDR locale sd-Deva-IN.
  static const sdDevaIN = MoneyLocale._('sd-Deva-IN', 368);

  /// CLDR locale sdh.
  static const sdh = MoneyLocale._('sdh', 369);

  /// CLDR locale sdh-IQ.
  static const sdhIQ = MoneyLocale._('sdh-IQ', 369);

  /// CLDR locale sdh-IR.
  static const sdhIR = MoneyLocale._('sdh-IR', 369);

  /// CLDR locale se.
  static const se = MoneyLocale._('se', 370);

  /// CLDR locale se-FI.
  static const seFI = MoneyLocale._('se-FI', 370);

  /// CLDR locale se-NO.
  static const seNO = MoneyLocale._('se-NO', 370);

  /// CLDR locale se-SE.
  static const seSE = MoneyLocale._('se-SE', 371);

  /// CLDR locale seh.
  static const seh = MoneyLocale._('seh', 372);

  /// CLDR locale seh-MZ.
  static const sehMZ = MoneyLocale._('seh-MZ', 372);

  /// CLDR locale ses.
  static const ses = MoneyLocale._('ses', 73);

  /// CLDR locale ses-ML.
  static const sesML = MoneyLocale._('ses-ML', 73);

  /// CLDR locale sg.
  static const sg = MoneyLocale._('sg', 373);

  /// CLDR locale sg-CF.
  static const sgCF = MoneyLocale._('sg-CF', 373);

  /// CLDR locale sgs.
  static const sgs = MoneyLocale._('sgs', 22);

  /// CLDR locale sgs-LT.
  static const sgsLT = MoneyLocale._('sgs-LT', 22);

  /// CLDR locale shi.
  static const shi = MoneyLocale._('shi', 6);

  /// CLDR locale shi-Latn.
  static const shiLatn = MoneyLocale._('shi-Latn', 6);

  /// CLDR locale shi-Latn-MA.
  static const shiLatnMA = MoneyLocale._('shi-Latn-MA', 6);

  /// CLDR locale shi-Tfng.
  static const shiTfng = MoneyLocale._('shi-Tfng', 6);

  /// CLDR locale shi-Tfng-MA.
  static const shiTfngMA = MoneyLocale._('shi-Tfng-MA', 6);

  /// CLDR locale shn.
  static const shn = MoneyLocale._('shn', 22);

  /// CLDR locale shn-MM.
  static const shnMM = MoneyLocale._('shn-MM', 22);

  /// CLDR locale shn-TH.
  static const shnTH = MoneyLocale._('shn-TH', 22);

  /// CLDR locale si.
  static const si = MoneyLocale._('si', 374);

  /// CLDR locale si-LK.
  static const siLK = MoneyLocale._('si-LK', 374);

  /// CLDR locale sid.
  static const sid = MoneyLocale._('sid', 0);

  /// CLDR locale sid-ET.
  static const sidET = MoneyLocale._('sid-ET', 0);

  /// CLDR locale sk.
  static const sk = MoneyLocale._('sk', 375);

  /// CLDR locale sk-SK.
  static const skSK = MoneyLocale._('sk-SK', 375);

  /// CLDR locale skr.
  static const skr = MoneyLocale._('skr', 22);

  /// CLDR locale skr-PK.
  static const skrPK = MoneyLocale._('skr-PK', 22);

  /// CLDR locale sl.
  static const sl = MoneyLocale._('sl', 376);

  /// CLDR locale sl-SI.
  static const slSI = MoneyLocale._('sl-SI', 376);

  /// CLDR locale sma.
  static const sma = MoneyLocale._('sma', 22);

  /// CLDR locale sma-NO.
  static const smaNO = MoneyLocale._('sma-NO', 22);

  /// CLDR locale sma-SE.
  static const smaSE = MoneyLocale._('sma-SE', 22);

  /// CLDR locale smj.
  static const smj = MoneyLocale._('smj', 22);

  /// CLDR locale smj-NO.
  static const smjNO = MoneyLocale._('smj-NO', 22);

  /// CLDR locale smj-SE.
  static const smjSE = MoneyLocale._('smj-SE', 22);

  /// CLDR locale smn.
  static const smn = MoneyLocale._('smn', 31);

  /// CLDR locale smn-FI.
  static const smnFI = MoneyLocale._('smn-FI', 31);

  /// CLDR locale sms.
  static const sms = MoneyLocale._('sms', 22);

  /// CLDR locale sms-FI.
  static const smsFI = MoneyLocale._('sms-FI', 22);

  /// CLDR locale sn.
  static const sn = MoneyLocale._('sn', 40);

  /// CLDR locale sn-ZW.
  static const snZW = MoneyLocale._('sn-ZW', 40);

  /// CLDR locale so.
  static const so = MoneyLocale._('so', 377);

  /// CLDR locale so-DJ.
  static const soDJ = MoneyLocale._('so-DJ', 378);

  /// CLDR locale so-ET.
  static const soET = MoneyLocale._('so-ET', 379);

  /// CLDR locale so-KE.
  static const soKE = MoneyLocale._('so-KE', 380);

  /// CLDR locale so-SO.
  static const soSO = MoneyLocale._('so-SO', 377);

  /// CLDR locale sq.
  static const sq = MoneyLocale._('sq', 381);

  /// CLDR locale sq-AL.
  static const sqAL = MoneyLocale._('sq-AL', 381);

  /// CLDR locale sq-MK.
  static const sqMK = MoneyLocale._('sq-MK', 382);

  /// CLDR locale sq-XK.
  static const sqXK = MoneyLocale._('sq-XK', 381);

  /// CLDR locale sr.
  static const sr = MoneyLocale._('sr', 383);

  /// CLDR locale sr-Cyrl.
  static const srCyrl = MoneyLocale._('sr-Cyrl', 383);

  /// CLDR locale sr-Cyrl-BA.
  static const srCyrlBA = MoneyLocale._('sr-Cyrl-BA', 383);

  /// CLDR locale sr-Cyrl-ME.
  static const srCyrlME = MoneyLocale._('sr-Cyrl-ME', 383);

  /// CLDR locale sr-Cyrl-RS.
  static const srCyrlRS = MoneyLocale._('sr-Cyrl-RS', 383);

  /// CLDR locale sr-Cyrl-XK.
  static const srCyrlXK = MoneyLocale._('sr-Cyrl-XK', 383);

  /// CLDR locale sr-Latn.
  static const srLatn = MoneyLocale._('sr-Latn', 384);

  /// CLDR locale sr-Latn-BA.
  static const srLatnBA = MoneyLocale._('sr-Latn-BA', 384);

  /// CLDR locale sr-Latn-ME.
  static const srLatnME = MoneyLocale._('sr-Latn-ME', 384);

  /// CLDR locale sr-Latn-RS.
  static const srLatnRS = MoneyLocale._('sr-Latn-RS', 384);

  /// CLDR locale sr-Latn-XK.
  static const srLatnXK = MoneyLocale._('sr-Latn-XK', 384);

  /// CLDR locale ss.
  static const ss = MoneyLocale._('ss', 385);

  /// CLDR locale ss-SZ.
  static const ssSZ = MoneyLocale._('ss-SZ', 385);

  /// CLDR locale ss-ZA.
  static const ssZA = MoneyLocale._('ss-ZA', 385);

  /// CLDR locale ssy.
  static const ssy = MoneyLocale._('ssy', 51);

  /// CLDR locale ssy-ER.
  static const ssyER = MoneyLocale._('ssy-ER', 51);

  /// CLDR locale st.
  static const st = MoneyLocale._('st', 386);

  /// CLDR locale st-LS.
  static const stLS = MoneyLocale._('st-LS', 387);

  /// CLDR locale st-ZA.
  static const stZA = MoneyLocale._('st-ZA', 386);

  /// CLDR locale su.
  static const su = MoneyLocale._('su', 388);

  /// CLDR locale su-Latn.
  static const suLatn = MoneyLocale._('su-Latn', 388);

  /// CLDR locale su-Latn-ID.
  static const suLatnID = MoneyLocale._('su-Latn-ID', 388);

  /// CLDR locale suz.
  static const suz = MoneyLocale._('suz', 22);

  /// CLDR locale suz-Deva.
  static const suzDeva = MoneyLocale._('suz-Deva', 22);

  /// CLDR locale suz-Deva-NP.
  static const suzDevaNP = MoneyLocale._('suz-Deva-NP', 22);

  /// CLDR locale suz-Sunu.
  static const suzSunu = MoneyLocale._('suz-Sunu', 22);

  /// CLDR locale suz-Sunu-NP.
  static const suzSunuNP = MoneyLocale._('suz-Sunu-NP', 22);

  /// CLDR locale sv.
  static const sv = MoneyLocale._('sv', 389);

  /// CLDR locale sv-AX.
  static const svAX = MoneyLocale._('sv-AX', 389);

  /// CLDR locale sv-FI.
  static const svFI = MoneyLocale._('sv-FI', 389);

  /// CLDR locale sv-SE.
  static const svSE = MoneyLocale._('sv-SE', 389);

  /// CLDR locale sw.
  static const sw = MoneyLocale._('sw', 390);

  /// CLDR locale sw-CD.
  static const swCD = MoneyLocale._('sw-CD', 391);

  /// CLDR locale sw-KE.
  static const swKE = MoneyLocale._('sw-KE', 392);

  /// CLDR locale sw-TZ.
  static const swTZ = MoneyLocale._('sw-TZ', 390);

  /// CLDR locale sw-UG.
  static const swUG = MoneyLocale._('sw-UG', 393);

  /// CLDR locale syr.
  static const syr = MoneyLocale._('syr', 394);

  /// CLDR locale syr-IQ.
  static const syrIQ = MoneyLocale._('syr-IQ', 394);

  /// CLDR locale syr-SY.
  static const syrSY = MoneyLocale._('syr-SY', 394);

  /// CLDR locale szl.
  static const szl = MoneyLocale._('szl', 395);

  /// CLDR locale szl-PL.
  static const szlPL = MoneyLocale._('szl-PL', 395);

  /// CLDR locale ta.
  static const ta = MoneyLocale._('ta', 396);

  /// CLDR locale ta-IN.
  static const taIN = MoneyLocale._('ta-IN', 396);

  /// CLDR locale ta-LK.
  static const taLK = MoneyLocale._('ta-LK', 397);

  /// CLDR locale ta-MY.
  static const taMY = MoneyLocale._('ta-MY', 398);

  /// CLDR locale ta-SG.
  static const taSG = MoneyLocale._('ta-SG', 399);

  /// CLDR locale te.
  static const te = MoneyLocale._('te', 400);

  /// CLDR locale te-IN.
  static const teIN = MoneyLocale._('te-IN', 400);

  /// CLDR locale teo.
  static const teo = MoneyLocale._('teo', 401);

  /// CLDR locale teo-KE.
  static const teoKE = MoneyLocale._('teo-KE', 402);

  /// CLDR locale teo-UG.
  static const teoUG = MoneyLocale._('teo-UG', 401);

  /// CLDR locale tg.
  static const tg = MoneyLocale._('tg', 403);

  /// CLDR locale tg-TJ.
  static const tgTJ = MoneyLocale._('tg-TJ', 403);

  /// CLDR locale th.
  static const th = MoneyLocale._('th', 404);

  /// CLDR locale th-TH.
  static const thTH = MoneyLocale._('th-TH', 404);

  /// CLDR locale ti.
  static const ti = MoneyLocale._('ti', 405);

  /// CLDR locale ti-ER.
  static const tiER = MoneyLocale._('ti-ER', 406);

  /// CLDR locale ti-ET.
  static const tiET = MoneyLocale._('ti-ET', 405);

  /// CLDR locale tig.
  static const tig = MoneyLocale._('tig', 51);

  /// CLDR locale tig-ER.
  static const tigER = MoneyLocale._('tig-ER', 51);

  /// CLDR locale tk.
  static const tk = MoneyLocale._('tk', 407);

  /// CLDR locale tk-TM.
  static const tkTM = MoneyLocale._('tk-TM', 407);

  /// CLDR locale tn.
  static const tn = MoneyLocale._('tn', 408);

  /// CLDR locale tn-BW.
  static const tnBW = MoneyLocale._('tn-BW', 409);

  /// CLDR locale tn-ZA.
  static const tnZA = MoneyLocale._('tn-ZA', 408);

  /// CLDR locale to.
  static const to = MoneyLocale._('to', 410);

  /// CLDR locale to-TO.
  static const toTO = MoneyLocale._('to-TO', 410);

  /// CLDR locale tok.
  static const tok = MoneyLocale._('tok', 411);

  /// CLDR locale tok-001.
  static const tok001 = MoneyLocale._('tok-001', 411);

  /// CLDR locale tpi.
  static const tpi = MoneyLocale._('tpi', 412);

  /// CLDR locale tpi-PG.
  static const tpiPG = MoneyLocale._('tpi-PG', 412);

  /// CLDR locale tr.
  static const tr = MoneyLocale._('tr', 413);

  /// CLDR locale tr-CY.
  static const trCY = MoneyLocale._('tr-CY', 413);

  /// CLDR locale tr-TR.
  static const trTR = MoneyLocale._('tr-TR', 413);

  /// CLDR locale trv.
  static const trv = MoneyLocale._('trv', 22);

  /// CLDR locale trv-TW.
  static const trvTW = MoneyLocale._('trv-TW', 22);

  /// CLDR locale trw.
  static const trw = MoneyLocale._('trw', 22);

  /// CLDR locale trw-PK.
  static const trwPK = MoneyLocale._('trw-PK', 22);

  /// CLDR locale ts.
  static const ts = MoneyLocale._('ts', 414);

  /// CLDR locale ts-ZA.
  static const tsZA = MoneyLocale._('ts-ZA', 414);

  /// CLDR locale tt.
  static const tt = MoneyLocale._('tt', 415);

  /// CLDR locale tt-RU.
  static const ttRU = MoneyLocale._('tt-RU', 415);

  /// CLDR locale twq.
  static const twq = MoneyLocale._('twq', 73);

  /// CLDR locale twq-NE.
  static const twqNE = MoneyLocale._('twq-NE', 73);

  /// CLDR locale tyv.
  static const tyv = MoneyLocale._('tyv', 416);

  /// CLDR locale tyv-RU.
  static const tyvRU = MoneyLocale._('tyv-RU', 416);

  /// CLDR locale tzm.
  static const tzm = MoneyLocale._('tzm', 31);

  /// CLDR locale tzm-MA.
  static const tzmMA = MoneyLocale._('tzm-MA', 31);

  /// CLDR locale ug.
  static const ug = MoneyLocale._('ug', 417);

  /// CLDR locale ug-CN.
  static const ugCN = MoneyLocale._('ug-CN', 417);

  /// CLDR locale uk.
  static const uk = MoneyLocale._('uk', 418);

  /// CLDR locale uk-UA.
  static const ukUA = MoneyLocale._('uk-UA', 418);

  /// CLDR locale und.
  static const und = MoneyLocale._('und', 22);

  /// CLDR locale ur.
  static const ur = MoneyLocale._('ur', 419);

  /// CLDR locale ur-IN.
  static const urIN = MoneyLocale._('ur-IN', 420);

  /// CLDR locale ur-PK.
  static const urPK = MoneyLocale._('ur-PK', 419);

  /// CLDR locale uz.
  static const uz = MoneyLocale._('uz', 421);

  /// CLDR locale uz-Arab.
  static const uzArab = MoneyLocale._('uz-Arab', 422);

  /// CLDR locale uz-Arab-AF.
  static const uzArabAF = MoneyLocale._('uz-Arab-AF', 422);

  /// CLDR locale uz-Cyrl.
  static const uzCyrl = MoneyLocale._('uz-Cyrl', 423);

  /// CLDR locale uz-Cyrl-UZ.
  static const uzCyrlUZ = MoneyLocale._('uz-Cyrl-UZ', 423);

  /// CLDR locale uz-Latn.
  static const uzLatn = MoneyLocale._('uz-Latn', 421);

  /// CLDR locale uz-Latn-UZ.
  static const uzLatnUZ = MoneyLocale._('uz-Latn-UZ', 421);

  /// CLDR locale vai.
  static const vai = MoneyLocale._('vai', 424);

  /// CLDR locale vai-Latn.
  static const vaiLatn = MoneyLocale._('vai-Latn', 424);

  /// CLDR locale vai-Latn-LR.
  static const vaiLatnLR = MoneyLocale._('vai-Latn-LR', 424);

  /// CLDR locale vai-Vaii.
  static const vaiVaii = MoneyLocale._('vai-Vaii', 424);

  /// CLDR locale vai-Vaii-LR.
  static const vaiVaiiLR = MoneyLocale._('vai-Vaii-LR', 424);

  /// CLDR locale ve.
  static const ve = MoneyLocale._('ve', 323);

  /// CLDR locale ve-ZA.
  static const veZA = MoneyLocale._('ve-ZA', 323);

  /// CLDR locale vec.
  static const vec = MoneyLocale._('vec', 425);

  /// CLDR locale vec-IT.
  static const vecIT = MoneyLocale._('vec-IT', 425);

  /// CLDR locale vi.
  static const vi = MoneyLocale._('vi', 426);

  /// CLDR locale vi-VN.
  static const viVN = MoneyLocale._('vi-VN', 426);

  /// CLDR locale vmw.
  static const vmw = MoneyLocale._('vmw', 278);

  /// CLDR locale vmw-MZ.
  static const vmwMZ = MoneyLocale._('vmw-MZ', 278);

  /// CLDR locale vo.
  static const vo = MoneyLocale._('vo', 22);

  /// CLDR locale vo-001.
  static const vo001 = MoneyLocale._('vo-001', 22);

  /// CLDR locale vun.
  static const vun = MoneyLocale._('vun', 249);

  /// CLDR locale vun-TZ.
  static const vunTZ = MoneyLocale._('vun-TZ', 249);

  /// CLDR locale wa.
  static const wa = MoneyLocale._('wa', 22);

  /// CLDR locale wa-BE.
  static const waBE = MoneyLocale._('wa-BE', 22);

  /// CLDR locale wae.
  static const wae = MoneyLocale._('wae', 427);

  /// CLDR locale wae-CH.
  static const waeCH = MoneyLocale._('wae-CH', 427);

  /// CLDR locale wal.
  static const wal = MoneyLocale._('wal', 0);

  /// CLDR locale wal-ET.
  static const walET = MoneyLocale._('wal-ET', 0);

  /// CLDR locale wbp.
  static const wbp = MoneyLocale._('wbp', 22);

  /// CLDR locale wbp-AU.
  static const wbpAU = MoneyLocale._('wbp-AU', 22);

  /// CLDR locale wo.
  static const wo = MoneyLocale._('wo', 428);

  /// CLDR locale wo-SN.
  static const woSN = MoneyLocale._('wo-SN', 428);

  /// CLDR locale xh.
  static const xh = MoneyLocale._('xh', 429);

  /// CLDR locale xh-ZA.
  static const xhZA = MoneyLocale._('xh-ZA', 429);

  /// CLDR locale xnr.
  static const xnr = MoneyLocale._('xnr', 270);

  /// CLDR locale xnr-IN.
  static const xnrIN = MoneyLocale._('xnr-IN', 270);

  /// CLDR locale xog.
  static const xog = MoneyLocale._('xog', 430);

  /// CLDR locale xog-UG.
  static const xogUG = MoneyLocale._('xog-UG', 430);

  /// CLDR locale yav.
  static const yav = MoneyLocale._('yav', 431);

  /// CLDR locale yav-CM.
  static const yavCM = MoneyLocale._('yav-CM', 431);

  /// CLDR locale yi.
  static const yi = MoneyLocale._('yi', 22);

  /// CLDR locale yi-UA.
  static const yiUA = MoneyLocale._('yi-UA', 22);

  /// CLDR locale yo.
  static const yo = MoneyLocale._('yo', 432);

  /// CLDR locale yo-BJ.
  static const yoBJ = MoneyLocale._('yo-BJ', 432);

  /// CLDR locale yo-NG.
  static const yoNG = MoneyLocale._('yo-NG', 432);

  /// CLDR locale yrl.
  static const yrl = MoneyLocale._('yrl', 433);

  /// CLDR locale yrl-BR.
  static const yrlBR = MoneyLocale._('yrl-BR', 433);

  /// CLDR locale yrl-CO.
  static const yrlCO = MoneyLocale._('yrl-CO', 433);

  /// CLDR locale yrl-VE.
  static const yrlVE = MoneyLocale._('yrl-VE', 433);

  /// CLDR locale yue.
  static const yue = MoneyLocale._('yue', 434);

  /// CLDR locale yue-Hans.
  static const yueHans = MoneyLocale._('yue-Hans', 434);

  /// CLDR locale yue-Hans-CN.
  static const yueHansCN = MoneyLocale._('yue-Hans-CN', 434);

  /// CLDR locale yue-Hant.
  static const yueHant = MoneyLocale._('yue-Hant', 434);

  /// CLDR locale yue-Hant-CN.
  static const yueHantCN = MoneyLocale._('yue-Hant-CN', 434);

  /// CLDR locale yue-Hant-HK.
  static const yueHantHK = MoneyLocale._('yue-Hant-HK', 434);

  /// CLDR locale yue-Hant-MO.
  static const yueHantMO = MoneyLocale._('yue-Hant-MO', 434);

  /// CLDR locale za.
  static const za = MoneyLocale._('za', 22);

  /// CLDR locale za-CN.
  static const zaCN = MoneyLocale._('za-CN', 22);

  /// CLDR locale zgh.
  static const zgh = MoneyLocale._('zgh', 6);

  /// CLDR locale zgh-MA.
  static const zghMA = MoneyLocale._('zgh-MA', 6);

  /// CLDR locale zh.
  static const zh = MoneyLocale._('zh', 435);

  /// CLDR locale zh-Hans.
  static const zhHans = MoneyLocale._('zh-Hans', 435);

  /// CLDR locale zh-Hans-CN.
  static const zhHansCN = MoneyLocale._('zh-Hans-CN', 435);

  /// CLDR locale zh-Hans-HK.
  static const zhHansHK = MoneyLocale._('zh-Hans-HK', 436);

  /// CLDR locale zh-Hans-MO.
  static const zhHansMO = MoneyLocale._('zh-Hans-MO', 437);

  /// CLDR locale zh-Hans-MY.
  static const zhHansMY = MoneyLocale._('zh-Hans-MY', 435);

  /// CLDR locale zh-Hans-SG.
  static const zhHansSG = MoneyLocale._('zh-Hans-SG', 438);

  /// CLDR locale zh-Hant.
  static const zhHant = MoneyLocale._('zh-Hant', 439);

  /// CLDR locale zh-Hant-HK.
  static const zhHantHK = MoneyLocale._('zh-Hant-HK', 440);

  /// CLDR locale zh-Hant-MO.
  static const zhHantMO = MoneyLocale._('zh-Hant-MO', 441);

  /// CLDR locale zh-Hant-MY.
  static const zhHantMY = MoneyLocale._('zh-Hant-MY', 439);

  /// CLDR locale zh-Hant-TW.
  static const zhHantTW = MoneyLocale._('zh-Hant-TW', 439);

  /// CLDR locale zh-Latn.
  static const zhLatn = MoneyLocale._('zh-Latn', 22);

  /// CLDR locale zh-Latn-CN.
  static const zhLatnCN = MoneyLocale._('zh-Latn-CN', 22);

  /// CLDR locale zu.
  static const zu = MoneyLocale._('zu', 442);

  /// CLDR locale zu-ZA.
  static const zuZA = MoneyLocale._('zu-ZA', 442);

  // END GENERATED LOCALE CONSTANTS

  /// The pinned locale-data release.
  static const cldrVersion = '48.0.0';

  /// All published locale identifiers, including CLDR default-content aliases.
  static Iterable<MoneyLocale> get values => _localeByTag.values;

  _LocaleData get _data => _locales[_dataIndex];

  /// The locale identifier, including an explicit numbering-system override.
  String get tag => _numberingOverride == null
      ? _localeId
      : '$_localeId-u-nu-$_numberingOverride';

  String get _numberingSystemName => _numberingOverride ?? _data.defaultSystem;

  /// Effective CLDR numeric numbering system.
  MoneyNumberingSystem get numberingSystem =>
      MoneyNumberingSystem.values.byName(_numberingSystemName);

  /// Numbering systems with an authoritative profile in this locale.
  Iterable<MoneyNumberingSystem> get numberingSystems =>
      _data.systems.keys.map(MoneyNumberingSystem.values.byName);

  /// The selected immutable numeric and pattern data.
  MoneyLocaleProfile get profile =>
      _profiles[_data.systems[_numberingSystemName]!];

  /// Selects a typed CLDR numeric numbering system explicitly.
  ///
  /// Throws [ArgumentError] if this locale has no currency profile for it.
  /// At string-based integration boundaries use [lookup] with a BCP 47 tag.
  MoneyLocale withNumberingSystem(MoneyNumberingSystem system) {
    final name = system.name;
    if (!_data.systems.containsKey(name)) {
      throw ArgumentError.value(
        system,
        'system',
        'No numeric currency profile for $_localeId',
      );
    }
    if (name == _numberingSystemName) {
      return this;
    }
    return MoneyLocale._(
      _localeId,
      _dataIndex,
      name == _data.defaultSystem ? null : name,
    );
  }

  /// Localized CLDR standard symbol, falling back to the ISO code.
  String symbolFor(String isoCode) =>
      _symbols[_data.symbolMap][isoCode] ?? isoCode;

  /// Currency-specific pattern and separator overrides, when supplied.
  CurrencyLocaleOverride? currencyOverride(String isoCode) =>
      _currencyOverrides[_data.overrideMap][isoCode];

  /// The unique legal-tender currency for the explicit region, if known.
  ///
  /// This optional convenience uses a pinned CLDR snapshot and never guesses
  /// the region from language/script or chooses among multiple tender
  /// currencies. It returns null if the catalogue lacks a matching currency.
  Currency? get defaultCurrency {
    final code = _regionCurrency[_regionOf(_localeId)];
    return code == null ? null : _currenciesByCode[code];
  }

  static final Map<String, Currency> _currenciesByCode = {
    for (final currency in CommonCurrencies().asList())
      if (currency.isIso && !currency.isDeprecated) currency.isoCode: currency,
  };

  static String? _regionOf(String tag) {
    for (final subtag in tag.split('-').skip(1)) {
      if (_regionPattern.hasMatch(subtag)) {
        return subtag;
      }
    }
    return null;
  }

  static final _regionPattern = RegExp(r'^(?:[A-Z]{2}|[0-9]{3})$');
  static final _languagePattern = RegExp(r'^[a-z]{2,8}$');
  static final _scriptPattern = RegExp(r'^[a-z]{4}$');
  static final _numberingPattern = RegExp(r'^[a-z0-9]{3,8}$');
  static final _variantPattern = RegExp(
    r'^(?:[a-z0-9]{5,8}|[0-9][a-z0-9]{3})$',
  );

  /// Reads the current host locale and performs strict [tryLookup].
  ///
  /// Native Dart uses [Platform.localeName](https://api.dart.dev/dart-io/Platform/localeName.html);
  /// web uses the browser's preferred language. The native value may not
  /// reflect live OS changes (Android fixes it for the running process;
  /// Linux derives it from LANG). A valid POSIX character-encoding suffix
  /// is ignored. Missing, throwing, malformed or unsupported locale values
  /// return null, including the special C and POSIX locales. This does not
  /// guess a regional locale or cache the result.
  static MoneyLocale? trySystem() => tryReadSystemLocale(tryLookup);

  /// Reads the current host locale, or returns the caller's explicit
  /// [fallback] if [trySystem] cannot resolve it.
  ///
  /// This is a snapshot, not a global default. Calling again reads the host
  /// getter, but the platform may keep its value unchanged. In Flutter,
  /// use the current localization context for live application locale changes.
  static MoneyLocale system({required MoneyLocale fallback}) =>
      trySystem() ?? fallback;

  /// Exact lookup with case-insensitive BCP 47 tags, or null if unsupported.
  ///
  /// Accepts '_' separators at integration boundaries. The only supported
  /// Unicode extension is `u-nu-<numbering system>`. Unsupported extensions
  /// never silently affect monetary values.
  static MoneyLocale? tryLookup(String tag) {
    final parsed = _parse(tag);
    if (parsed == null) {
      return null;
    }
    final (id, system) = parsed;
    final locale = _find(id);
    return _withSystemOrNull(locale, system);
  }

  /// Exact lookup, throwing for unknown locales or numbering systems.
  static MoneyLocale lookup(String tag) =>
      tryLookup(tag) ??
      (throw ArgumentError.value(tag, 'tag', 'Unsupported MoneyLocale'));

  /// Explicitly resolves an unknown locale with CLDR parent inheritance.
  ///
  /// Exact equivalents are tried first; then CLDR parents and region/variant
  /// truncation. An unsupported script does not fall back to another script:
  /// the final fallback is the neutral [MoneyLocale.und]. Unknown numbering
  /// systems and malformed tags throw rather than silently changing digits.
  static MoneyLocale resolve(String tag) {
    final parsed = _parse(tag);
    if (parsed == null) {
      throw ArgumentError.value(tag, 'tag', 'Malformed locale or extension');
    }
    final (id, system) = parsed;
    var candidate = id;
    final explicitScript = id
        .split('-')
        .skip(1)
        .where(_scriptPattern.hasMatch)
        .firstOrNull;
    while (true) {
      final locale = _find(candidate);
      if (locale != null) {
        if (explicitScript == null ||
            candidate == 'und' ||
            _effectiveScripts[locale._localeId.toLowerCase()] ==
                explicitScript) {
          return _withSystemOrNull(locale, system) ??
              (throw ArgumentError.value(
                tag,
                'tag',
                'Unsupported numbering system for resolved locale',
              ));
        }
      }
      if (candidate == 'und') {
        throw StateError('CLDR root locale missing');
      }
      candidate =
          _parentTags[candidate] ??
          (candidate.contains('-')
              ? candidate.substring(0, candidate.lastIndexOf('-'))
              : 'und');
    }
  }

  static MoneyLocale? _find(String id) {
    final exact = _localeByTag[id] ?? _localeByTag[_equivalentTags[id]];
    if (exact != null) {
      return exact;
    }
    final canonical = _canonicalizeAlias(id);
    return _localeByTag[canonical] ?? _localeByTag[_equivalentTags[canonical]];
  }

  static String _canonicalizeAlias(String id) {
    final parts = id.split('-');
    var language = parts.first;
    String? script;
    String? region;
    final variants = <String>[];
    for (final part in parts.skip(1)) {
      if (script == null && _scriptPattern.hasMatch(part)) {
        script = _scriptAliases[part] ?? part;
      } else if (region == null &&
          _regionPattern.hasMatch(part.toUpperCase())) {
        region = _regionAliases[part] ?? part;
      } else {
        variants.add(_variantAliases[part] ?? part);
      }
    }
    final replacement = _languageAliases[language];
    if (replacement != null) {
      final aliases = replacement.split('-');
      language = aliases.first;
      for (final part in aliases.skip(1)) {
        if (_scriptPattern.hasMatch(part)) {
          script ??= part;
        } else {
          region ??= part;
        }
      }
    }
    final result = [language];
    if (script != null) {
      result.add(script);
    }
    if (region != null) {
      result.add(region);
    }
    result.addAll(variants);
    return result.join('-');
  }

  static MoneyLocale? _withSystemOrNull(MoneyLocale? locale, String? system) {
    if (locale == null || system == null) {
      return locale;
    }
    if (!locale._data.systems.containsKey(system)) {
      return null;
    }
    return locale.withNumberingSystem(
      MoneyNumberingSystem.values.byName(system),
    );
  }

  static (String, String?)? _parse(String tag) {
    final parts = tag.toLowerCase().replaceAll('_', '-').split('-');
    if (!_languagePattern.hasMatch(parts.first)) {
      return null;
    }
    var end = parts.length;
    String? system;
    final extension = parts.indexOf('u');
    if (extension >= 0) {
      if (parts.length != extension + 3 ||
          parts[extension + 1] != 'nu' ||
          !_numberingPattern.hasMatch(parts.last)) {
        return null;
      }
      end = extension;
      system = parts.last;
    }
    var index = 1;
    if (index < end && _scriptPattern.hasMatch(parts[index])) {
      index++;
    }
    if (index < end && _regionPattern.hasMatch(parts[index].toUpperCase())) {
      index++;
    }
    for (; index < end; index++) {
      if (!_variantPattern.hasMatch(parts[index])) {
        return null;
      }
    }
    return (parts.take(end).join('-'), system);
  }

  @override
  bool operator ==(Object other) =>
      other is MoneyLocale &&
      other._localeId == _localeId &&
      other._numberingSystemName == _numberingSystemName;

  @override
  int get hashCode => Object.hash(_localeId, _numberingSystemName);

  @override
  String toString() => tag;
}
