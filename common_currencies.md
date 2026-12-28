# Common Currencies

This document is auto-generated from `tool/currencies.yaml` by `tool/update_currencies.dart`.

Currencies are taken from:
https://www.six-group.com/dam/download/financial-information/data-center/iso-currrency/lists/list-one.xml
https://raw.githubusercontent.com/unicode-org/cldr-json/48.0.0/cldr-json

Each row represents a currency available via the `CommonCurrencies` class:

```dart
final common = CommonCurrencies();
final usd = common.usd;
final amount = Money.fromInt(2500, currency: usd);
print(amount); // $25.00
```

**Total currencies:** 192

Run:

```bash
dart tool/update_currencies.dart
```

| Code | Common | ISO | Name | Country | Unit | Symbol | Pattern | Group Sep | Decimal Sep | Decimal Digits |
|------|--------|-----|------|---------|------|--------|---------|-----------|-------------|----------------|
| ADA | ada | No | Cardano | Digital | Cardano | $ | s#,##0.00 | , | . | 6 |
| AED | aed | Yes | UAE Dirham | United Arab Emirates | Dirham | د.إ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| AFN | afn | Yes | Afghani | Afghanistan | Afghani | ؋ | s #,##0.00 | , | . | 2 |
| ALL | all | Yes | Lek | Albania | Lek | L | s#,##0.00 | , | . | 2 |
| AMD | amd | Yes | Armenian Dram | Armenia | Dram | ֏ | #,##0.00s | , | . | 2 |
| ANG | ang | No | Netherlands Antillean Guilder | Curaçao and Sint Maarten | Guilder | ƒ | s #,##0.00;s -#,##0.00 | . | , | 2 |
| AOA | aoa | Yes | Kwanza | Angola | Kwanza | Kz | #,##0.00 s | . | , | 2 |
| ARS | ars | Yes | Argentine Peso | Argentina | Peso | $ | s #,##0.00 | . | , | 2 |
| AUD | aud | Yes | Australian Dollar | Australian | Dollar | $ | s#,##0.00 | , | . | 2 |
| AWG | awg | Yes | Aruban Florin | Aruba | Florin | ƒ | s #,##0.00;s -#,##0.00 | . | , | 2 |
| AZN | azn | Yes | Azerbaijan Manat | Azerbaijan | Manat | ₼ | s#,##0.00 | , | . | 2 |
| BAM | bam | Yes | Convertible Mark | Bosnia and Herzegovina | Mark | KM | s#,##0.00 | . | , | 2 |
| BBD | bbd | Yes | Barbados Dollar | Barbados | Dollar | $ | s#,##0.00 | , | . | 2 |
| BCH | bch | No | Bitcoin Cash | Digital | Bitcoin Cash | ₿ | s#,##0.00000000 | , | . | 8 |
| BDT | bdt | Yes | Taka | Bangladesh | Taka | ৳ | s#,##0.00 | , | . | 2 |
| BGN | bgn | No | Bulgarian Lev | Bulgaria | Lev | лв | s#,##0.00 |   | , | 2 |
| BHD | bhd | Yes | Bahraini Dinar | Bahrain | Dinar | .د.ب | #,##0.000s | , | . | 3 |
| BIF | bif | Yes | Burundi Franc | Burundi | Franc | FBu | s#,##0 | , | . | 0 |
| BMD | bmd | Yes | Bermudian Dollar | Bermuda | Dollar | $ | s#,##0.00 | , | . | 2 |
| BNB | bnb | No | BNB | Digital | BNB | $ | s#,##0.00 | , | . | 18 |
| BND | bnd | Yes | Brunei Dollar | Brunei | Dollar | $ | s #,##0.00 | . | , | 2 |
| BOB | bob | Yes | Boliviano | Bolivia | Boliviano | Bs. | s#,##0.00 | . | , | 2 |
| BOV | bov | Yes | Mvdol | BOLIVIA (PLURINATIONAL STATE OF) | Mvdol | $ | s#,##0.00 | . | , | 2 |
| BRL | brl | Yes | Brazilian Real | Brazil | Real | R$ | s#,##0.00 | . | , | 2 |
| BSD | bsd | Yes | Bahamian Dollar | Bahamas | Dollar | $ | s#,##0.00 | , | . | 2 |
| BTC | btc | No | Bitcoin | Digital | Bitcoin | ₿ | s#,##0.00000000 | , | . | 8 |
| BTN | btn | Yes | Ngultrum | Bhutan | Ngultrum | Nu. | s#,##0.00 | , | . | 2 |
| BWP | bwp | Yes | Pula | Botswana | Pula | P | s#,##0.00 | , | . | 2 |
| BYN | byn | Yes | Belarusian Ruble | Belarus | Ruble | Br | #,##0.00 s |   | , | 2 |
| BZD | bzd | Yes | Belize Dollar | Belize | Dollar | $ | s#,##0.00 | , | . | 2 |
| CAD | cad | Yes | Canadian Dollar | Canada | Dollar | $ | s#,##0.00 | , | . | 2 |
| CDF | cdf | Yes | Congolese Franc | Congo (DRC) | Franc | FC | #,##0.00 s |   | , | 2 |
| CHE | che | Yes | WIR Euro | SWITZERLAND | WIR Euro | $ | s #,##0.00;s-#,##0.00 | ' | . | 2 |
| CHF | chf | Yes | Swiss Franc | Switzerland | Franc | fr | s #,##0.00;s-#,##0.00 | ' | . | 2 |
| CHW | chw | Yes | WIR Franc | SWITZERLAND | WIR Franc | $ | s #,##0.00;s-#,##0.00 | ' | . | 2 |
| CLF | clf | Yes | Unidad de Fomento | CHILE | Unidad de Fomento | $ | s#,##0.0000;s-#,##0.0000 | . | , | 4 |
| CLP | clp | Yes | Chilean Peso | Chile | Peso | $ | s#,##0 | , | . | 0 |
| CNY | cny | Yes | Yuan Renminbi | China | Renminbi | ¥ | s#,##0.00 | , | . | 2 |
| COP | cop | Yes | Colombian Peso | Colombia | Peso | $ | #,##0.00s | . | , | 2 |
| COU | cou | Yes | Unidad de Valor Real | COLOMBIA | Unidad de Valor Real | $ | s #,##0.00 | . | , | 2 |
| CRC | crc | Yes | Costa Rican Colon | Costa Rica | Colón | ₡ | s#,##0.00 | . | , | 2 |
| CUP | cup | Yes | Cuban Peso | Cuba | Peso | $ | s#,##0.00 | , | . | 2 |
| CVE | cve | Yes | Cabo Verde Escudo | Cape Verde | Escudo | $ | #,##0.00 s |   | , | 2 |
| CZK | czk | Yes | Czech Koruna | Czech | Koruna | Kč | #,##0.00s | . | , | 2 |
| DJF | djf | Yes | Djiboutian Franc | Djibouti | Franc | Fdj | s#,##0 | , | . | 0 |
| DKK | dkk | Yes | Danish Krone | Denmark | Krone | kr | s#,##0.00 | . | , | 2 |
| DOGE | doge | No | Dogecoin | Digital | Dogecoin | $ | s#,##0.00 | , | . | 8 |
| DOP | dop | Yes | Dominican Peso | Dominican Republic | Peso | $ | s#,##0.00 | , | . | 2 |
| DZD | dzd | Yes | Algerian Dinar | Algeria | Dinar | د.ج | #,##0.00s | , | . | 2 |
| EGP | egp | Yes | Egyptian Pound | Egypt | Pound | £ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| ERN | ern | Yes | Nakfa | Eritrea | Nakfa | Nfk | s#,##0.00 | , | . | 2 |
| ETB | etb | Yes | Ethiopian Birr | Ethiopia | Birr | Br | s#,##0.00 | , | . | 2 |
| ETH | eth | No | Ethereum | Digital | Ether | $ | s#,##0.00 | , | . | 18 |
| EUR | euro | Yes | Euro | European Union | Euro | € | #,##0.00s | . | , | 2 |
| FJD | fjd | Yes | Fiji Dollar | Fiji | Dollar | $ | s#,##0.00 | , | . | 2 |
| FKP | fkp | Yes | Falkland Islands Pound | Falkland Islands | Pound | £ | s#,##0.00 | , | . | 2 |
| GBP | gbp | Yes | Pound Sterling | Britan | Pound Sterling | £ | s#,##0.00 | , | . | 2 |
| GEL | gel | Yes | Lari | Georgia | Lari | ₾ | s#,##0.00 |   | , | 2 |
| GHS | ghs | Yes | Ghana Cedi | Ghana | Cedi | ₵ | s#,##0.00 | , | . | 2 |
| GIP | gip | Yes | Gibraltar Pound | Gibraltar | Pound | £ | s#,##0.00 | , | . | 2 |
| GMD | gmd | Yes | Dalasi | Gambia | Dalasi | D | s#,##0.00 | , | . | 2 |
| GNF | gnf | Yes | Guinean Franc | Guinea | Franc | FG | s#,##0 | , | . | 0 |
| GTQ | gtq | Yes | Quetzal | Guatemala | Quetzal | Q | s#,##0.00 | , | . | 2 |
| GYD | gyd | Yes | Guyana Dollar | Guyana | Dollar | $ | s#,##0.00 | , | . | 2 |
| HKD | hkd | Yes | Hong Kong Dollar | Hong Kong | Dollar | $ | s#,##0.00 | , | . | 2 |
| HNL | hnl | Yes | Lempira | Honduras | Lempira | L | s#,##0.00 | , | . | 2 |
| HTG | htg | Yes | Gourde | Haiti | Gourde | G | s#,##0.00 | , | . | 2 |
| HUF | huf | Yes | Forint | Hungary | Forint | Ft | s#,##0 | , | . | 2 |
| IDR | idr | Yes | Rupiah | Indonesia | Rupiah | Rp | s#,##0.00 | , | . | 2 |
| ILS | ils | Yes | New Israeli Sheqel | Israel | Shekel | ₪ | s#,##0.00 | , | . | 2 |
| INR | inr | Yes | Indian Rupee | Indian | Rupee | ₹ | s#,##,##0.00 | , | . | 2 |
| IQD | iqd | Yes | Iraqi Dinar | Iraq | Dinar | ع.د | #,##0.000s | , | . | 3 |
| IRR | irr | Yes | Iranian Rial | Iran | Rial | ﷼ | s#,##0.00 | , | . | 2 |
| ISK | isk | Yes | Iceland Krona | Iceland | Krona | kr | s#,##0 | , | . | 0 |
| JMD | jmd | Yes | Jamaican Dollar | Jamaica | Dollar | $ | s#,##0.00 | , | . | 2 |
| JOD | jod | Yes | Jordanian Dinar | Jordan | Dinar | د.ا | #,##0.000s | , | . | 3 |
| JPY | jpy | Yes | Yen | Japanese | Yen | ¥ | s#,##0 | , | . | 0 |
| KES | kes | Yes | Kenyan Shilling | Kenya | Shilling | KSh | s #,##0.00 | , | . | 2 |
| KGS | kgs | Yes | Som | Kyrgyzstan | Som | с | s#,##0.00 | , | . | 2 |
| KHR | khr | Yes | Riel | Cambodia | Riel | ៛ | s#,##0.00 | , | . | 2 |
| KMF | kmf | Yes | Comorian Franc | Comoros | Franc | CF | s#,##0 | , | . | 0 |
| KPW | kpw | Yes | North Korean Won | North Korea | Won | ₩ | s#,##0.00 | , | . | 2 |
| KRW | krw | Yes | Won | South Korean | Won | ₩ | s#,##0 | , | . | 0 |
| KWD | kwd | Yes | Kuwaiti Dinar | Kuwait | Dinar | د.ك | #,##0.000s | , | . | 3 |
| KYD | kyd | Yes | Cayman Islands Dollar | Cayman Islands | Dollar | $ | s#,##0.00 | , | . | 2 |
| KZT | kzt | Yes | Tenge | Kazakhstan | Tenge | ₸ | #,##0.00 s |   | , | 2 |
| LAK | lak | Yes | Lao Kip | Laos | Kip | ₭ | s#,##0.00 | , | . | 2 |
| LBP | lbp | Yes | Lebanese Pound | Lebanon | Pound | ل.ل | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| LKR | lkr | Yes | Sri Lanka Rupee | Sri Lanka | Rupee | Rs | s#,##0.00 | , | . | 2 |
| LRD | lrd | Yes | Liberian Dollar | Liberia | Dollar | $ | s#,##0.00 | , | . | 2 |
| LSL | lsl | Yes | Loti | Lesotho | Loti | L | s#,##0.00 | , | . | 2 |
| LTC | ltc | No | Litecoin | Digital | Litecoin | $ | s#,##0.00 | , | . | 8 |
| LYD | lyd | Yes | Libyan Dinar | Libya | Dinar | ل.د | #,##0.000s | . | , | 3 |
| MAD | mad | Yes | Moroccan Dirham | Morocco | Dirham | د.م. | ‏#,##0.00 s;‏‎-#,##0.00 s |   | , | 2 |
| MDL | mdl | Yes | Moldovan Leu | Moldova | Leu | L | #,##0.00 s | . | , | 2 |
| MGA | mga | Yes | Malagasy Ariary | Madagascar | Ariary | Ar | s#,##0.00 | , | . | 2 |
| MKD | mkd | Yes | Denar | North Macedonia | Denar | ден | s#,##0.00 | . | , | 2 |
| MMK | mmk | Yes | Kyat | Myanmar (Burma) | Kyat | K | s#,##0.00 | , | . | 2 |
| MNT | mnt | Yes | Tugrik | Mongolia | Tugrik | ₮ | s#,##0.00 | , | . | 2 |
| MOP | mop | Yes | Pataca | Macao | Pataca | $ | s#,##0.00 | , | . | 2 |
| MRU | mru | Yes | Ouguiya | Mauritania | Ouguiya | UM | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| MUR | mur | Yes | Mauritius Rupee | Mauritius | Rupee | ₨ | #,##0.00 s |   | , | 2 |
| MVR | mvr | Yes | Rufiyaa | Maldives | Rufiyaa | ރ. | s#,##0.00 | , | . | 2 |
| MWK | mwk | Yes | Malawi Kwacha | Malawi | Kwacha | MK | s#,##0.00 | , | . | 2 |
| MXN | mxn | Yes | Mexican Peso | Mexican | Peso | $ | s#,##0.00 | , | . | 2 |
| MXV | mxv | Yes | Mexican Unidad de Inversion (UDI) | MEXICO | Mexican Unidad de Inversion (UDI) | $ | s#,##0.00 | , | . | 2 |
| MYR | myr | Yes | Malaysian Ringgit | Malaysia | Ringgit | RM | s #,##0.00 | . | , | 2 |
| MZN | mzn | Yes | Mozambique Metical | Mozambique | Metical | MT | #,##0.00 s |   | , | 2 |
| NAD | nad | Yes | Namibia Dollar | Namibia | Dollar | $ | s#,##0.00 |   | , | 2 |
| NGN | ngn | Yes | Naira | Nigerian | Naira | ₦ | s#,##0.00 | , | . | 2 |
| NIO | nio | Yes | Cordoba Oro | Nicaragua | Córdoba | $ | s#,##0.00 | , | . | 2 |
| NOK | nok | Yes | Norwegian Krone | Norwegian | Krone | kr | s#,##0.00 | , | . | 2 |
| NPR | npr | Yes | Nepalese Rupee | Nepal | Rupee | रू | s#,##0.00 | , | . | 2 |
| NZD | nzd | Yes | New Zealand Dollar | New Zealand | Dollar | $ | s#,##0.00 | , | . | 2 |
| OMR | omr | Yes | Rial Omani | Oman | Rial | ر.ع. | #,##0.000s | , | . | 3 |
| PAB | pab | Yes | Balboa | Panama | Balboa | B/. | s#,##0.00 | , | . | 2 |
| PEN | pen | Yes | Sol | Peru | Sol | S/. | s #,##0.00 | , | . | 2 |
| PGK | pgk | Yes | Kina | Papua New Guinea | Kina | K | s#,##0.00 | , | . | 2 |
| PHP | php | Yes | Philippine Peso | Philippines | Peso | ₱ | s#,##0.00 | , | . | 2 |
| PKR | pkr | Yes | Pakistan Rupee | Pakistan | Rupee | ₨ | s#,##0.00 | , | . | 2 |
| PLN | pln | Yes | Zloty | Polish | Zloty | zł | #,##0.00s | . | , | 2 |
| PYG | pyg | Yes | Guarani | Paraguay | Guarani | ₲ | s#,##0 | . | , | 0 |
| QAR | qar | Yes | Qatari Rial | Qatar | Riyal | ر.ق | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| RON | ron | Yes | Romanian Leu | Romania | Leu | lei | s#,##0.00 | . | , | 2 |
| RSD | rsd | Yes | Serbian Dinar | Serbia | Dinar | дин | s#,##0.00 | . | , | 2 |
| RUB | rub | Yes | Russian Ruble | Russia | Ruble | ₽ | s#,##0.00 | , | . | 2 |
| RWF | rwf | Yes | Rwanda Franc | Rwanda | Franc | RF | s#,##0 | , | . | 0 |
| SAR | sar | Yes | Saudi Riyal | Saudi Arabia | Riyal | ر.س | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| SBD | sbd | Yes | Solomon Islands Dollar | Solomon Islands | Dollar | $ | s#,##0.00 | , | . | 2 |
| SCR | scr | Yes | Seychelles Rupee | Seychelles | Rupee | ₨ | #,##0.00 s |   | , | 2 |
| SDG | sdg | Yes | Sudanese Pound | Sudan | Pound | £ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| SEK | sek | Yes | Swedish Krona | Sweden | Krona | kr | s#,##0.00 |   | , | 2 |
| SGD | sgd | Yes | Singapore Dollar | Singapore | Dollar | $ | s#,##0.00 | , | . | 2 |
| SHP | shp | Yes | Saint Helena Pound | Saint Helena | Pound | £ | s#,##0.00 | , | . | 2 |
| SLE | sle | Yes | Leone | Sierra Leone | Leone | Le | s#,##0.00 | , | . | 2 |
| SOL | sol | No | Solana | Digital | Solana | $ | s#,##0.00 | , | . | 9 |
| SOS | sos | Yes | Somali Shilling | Somalia | Shilling | Sh | s#,##0.00 | , | . | 2 |
| SRD | srd | Yes | Surinam Dollar | Suriname | Dollar | $ | s #,##0.00;s -#,##0.00 | . | , | 2 |
| SSP | ssp | Yes | South Sudanese Pound | South Sudan | Pound | £ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| STN | stn | Yes | Dobra | São Tomé and Príncipe | Dobra | Db | #,##0.00 s |   | , | 2 |
| SVC | svc | Yes | El Salvador Colon | EL SALVADOR | El Salvador Colon | $ | s#,##0.00 | , | . | 2 |
| SYP | syp | Yes | Syrian Pound | Syria | Pound | £ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| SZL | szl | Yes | Lilangeni | Eswatini | Lilangeni | E | s#,##0.00 | , | . | 2 |
| THB | thb | Yes | Baht | Thailand | Baht | ฿ | s#,##0.00 | , | . | 2 |
| TJS | tjs | Yes | Somoni | Tajikistan | Somoni | ЅМ | s#,##0.00 | , | . | 2 |
| TMT | tmt | Yes | Turkmenistan New Manat | Turkmenistan | Manat | m | s#,##0.00 | , | . | 2 |
| TND | tnd | Yes | Tunisian Dinar | Tunisia | Dinar | د.ت | #,##0.000s | . | , | 3 |
| TOP | top | Yes | Pa’anga | Tonga | Paʻanga | $ | s#,##0.00 | , | . | 2 |
| TRY | ltry | Yes | Turkish Lira | Turkish | Lira | ₺ | s#,##0.00 | , | . | 2 |
| TTD | ttd | Yes | Trinidad and Tobago Dollar | Trinidad and Tobago | Dollar | $ | s#,##0.00 | , | . | 2 |
| TWD | twd | Yes | New Taiwan Dollar | New Taiwan | Dollar | $ | s#,##0 | , | . | 0 |
| TZS | tzs | Yes | Tanzanian Shilling | Tanzania | Shilling | Sh | s#,##0.00 | , | . | 2 |
| UAH | uah | Yes | Hryvnia | Ukraine | Hryvnia | ₴ | s#,##0.00 | , | . | 2 |
| UGX | ugx | Yes | Uganda Shilling | Uganda | Shilling | USh | s#,##0 | , | . | 0 |
| USD | usd | Yes | US Dollar | United States of America | Dollar | $ | s#,##0.00 | , | . | 2 |
| USDC | usdc | No | USD Coin | Digital | USD Coin | $ | s#,##0.00 | , | . | 6 |
| USDT | usdt | No | Tether | Digital | Tether | $ | s#,##0.00 | , | . | 6 |
| USN | usn | Yes | US Dollar (Next day) | UNITED STATES OF AMERICA (THE) | US Dollar (Next day) | $ | s#,##0.00 | , | . | 2 |
| UYI | uyi | Yes | Uruguay Peso en Unidades Indexadas (UI) | URUGUAY | Uruguay Peso en Unidades Indexadas (UI) | $ | s #,##0.00 | . | , | 0 |
| UYU | uyu | Yes | Peso Uruguayo | Uruguay | Peso | $ | s #,##0.00 | . | , | 2 |
| UYW | uyw | Yes | Unidad Previsional | URUGUAY | Unidad Previsional | $ | s #,##0.0000 | . | , | 4 |
| UZS | uzs | Yes | Uzbekistan Sum | Uzbekistan | Som | soʻm | s#,##0.00 | , | . | 2 |
| VED | ved | Yes | Bolívar Soberano | VENEZUELA (BOLIVARIAN REPUBLIC OF) | Bolívar Soberano | $ | s#,##0.00;s-#,##0.00 | . | , | 2 |
| VES | ves | Yes | Bolívar Soberano | Venezuela | Bolívar | Bs | s#,##0.00;s-#,##0.00 | . | , | 2 |
| VND | vnd | Yes | Dong | Vietnam | Dong | ₫ | s#,##0 | . | , | 0 |
| VUV | vuv | Yes | Vatu | Vanuatu | Vatu | Vt | s#,##0 | , | . | 0 |
| WST | wst | Yes | Tala | Samoa | Tala | $ | s#,##0.00 | , | . | 2 |
| XAD | xad | Yes | Arab Accounting Dinar | ARAB MONETARY FUND | Arab Accounting Dinar | $ | s#,##0.00 | , | . | 2 |
| XAF | xaf | Yes | Central African CFA Franc | Central African States | Franc | FCFA | s#,##0 |   | . | 0 |
| XAG | xag | Yes | Silver | ZZ11_Silver | Silver | $ | s#,##0.00 | , | . | 0 |
| XAU | xau | Yes | Gold | ZZ08_Gold | Gold | $ | s#,##0.00 | , | . | 0 |
| XBA | xba | Yes | Bond Markets Unit European Composite Unit (EURCO) | ZZ01_Bond Markets Unit European_EURCO | Bond Markets Unit European Composite Unit (EURCO) | $ | s#,##0.00 | , | . | 0 |
| XBB | xbb | Yes | Bond Markets Unit European Monetary Unit (E.M.U.-6) | ZZ02_Bond Markets Unit European_EMU-6 | Bond Markets Unit European Monetary Unit (E.M.U.-6) | $ | s#,##0.00 | , | . | 0 |
| XBC | xbc | Yes | Bond Markets Unit European Unit of Account 9 (E.U.A.-9) | ZZ03_Bond Markets Unit European_EUA-9 | Bond Markets Unit European Unit of Account 9 (E.U.A.-9) | $ | s#,##0.00 | , | . | 0 |
| XBD | xbd | Yes | Bond Markets Unit European Unit of Account 17 (E.U.A.-17) | ZZ04_Bond Markets Unit European_EUA-17 | Bond Markets Unit European Unit of Account 17 (E.U.A.-17) | $ | s#,##0.00 | , | . | 0 |
| XCD | xcd | Yes | East Caribbean Dollar | East Caribbean | Dollar | $ | s#,##0.00 | , | . | 2 |
| XCG | xcg | Yes | Caribbean Guilder | Multiple | Caribbean Guilder | $ | s#,##0.00 | , | . | 2 |
| XDR | xdr | Yes | SDR (Special Drawing Right) | INTERNATIONAL MONETARY FUND (IMF) | SDR (Special Drawing Right) | $ | s#,##0.00 | , | . | 0 |
| XNO | xno | No | Nano | Digital | Nano | Ӿ | s#,##0.000000 | , | . | 30 |
| XOF | xof | Yes | CFA Franc BCEAO | West African States | Franc | CFA | s#,##0 |   | , | 0 |
| XPD | xpd | Yes | Palladium | ZZ09_Palladium | Palladium | $ | s#,##0.00 | , | . | 0 |
| XPF | xpf | Yes | CFP Franc | French Polynesia, New Caledonia, Wallis and Futuna | Franc | F | s#,##0 | , | . | 0 |
| XPT | xpt | Yes | Platinum | ZZ10_Platinum | Platinum | $ | s#,##0.00 | , | . | 0 |
| XRP | xrp | No | XRP | Digital | XRP | $ | s#,##0.00 | , | . | 6 |
| XSU | xsu | Yes | Sucre | SISTEMA UNITARIO DE COMPENSACION REGIONAL DE PAGOS "SUCRE" | Sucre | $ | s#,##0.00 | , | . | 0 |
| XTS | xts | Yes | Codes specifically reserved for testing purposes | ZZ06_Testing_Code | Codes specifically reserved for testing purposes | $ | s#,##0.00 | , | . | 0 |
| XUA | xua | Yes | ADB Unit of Account | MEMBER COUNTRIES OF THE AFRICAN DEVELOPMENT BANK GROUP | ADB Unit of Account | $ | s#,##0.00 | , | . | 0 |
| XXX | xxx | Yes | The codes assigned for transactions where no currency is involved | ZZ07_No_Currency | The codes assigned for transactions where no currency is involved | $ | s#,##0.00 | , | . | 0 |
| YER | yer | Yes | Yemeni Rial | Yemen | Rial | ﷼ | ‏#,##0.00 s;‏‎-#,##0.00 s | , | . | 2 |
| ZAR | zar | Yes | Rand | South African | Rand | R | s#,##0.00 | , | . | 2 |
| ZMW | zmw | Yes | Zambian Kwacha | Zambia | Kwacha | ZK | s#,##0.00 | , | . | 2 |
| ZWG | zwg | Yes | Zimbabwe Gold | ZIMBABWE | Zimbabwe Gold | $ | s#,##0.00 | , | . | 2 |
