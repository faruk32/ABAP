@EndUserText.label: 'Download Payer Rate'
@Metadata.allowExtensions: true

define abstract entity ZDOWNLOAD_PAYER_RATE
{
  payer      : zpayer;
  uhid       : zpatient_id;
  name       : abap.char(50);
  matnr      : matnr;
  slno       : zslno;
  matdesc    : zmat_desc;
  matgrp     : zmat_group;
  form       : zsform;
  cuky_field : abap.cuky;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate       : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate1      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate2      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate3      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate4      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate5      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate6      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate7      : zamount;
  @Semantics.amount.currencyCode : 'cuky_field'
  rate8      : zamount;
  gedis      : abap.dec(5,2);
  icudis     : abap.dec(5,2);
  exedis     : abap.dec(5,2);
  doudis     : abap.dec(5,2);
  sindis     : abap.dec(5,2);
  suidis     : abap.dec(5,2);
  isodis     : abap.dec(5,2);
  outdis     : abap.dec(5,2);
  validfo    : abap.dats;
  validto    : abap.dats;

}
