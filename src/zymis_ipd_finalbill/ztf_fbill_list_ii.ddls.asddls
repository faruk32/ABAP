@EndUserText.label: 'Table Fanction of Final Bill List2'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ClientHandling.clientSafe:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@ClientHandling.type: #CLIENT_DEPENDENT
define table function ZTF_FBILL_LIST_II
  //with parameters parameter_name : parameter_type
returns
{
  client          : abap.clnt;
  patientId       : zpatient_id;
  admno           : zadm_id;
  fbillno         : zipd_bill;
  patientname     : abap.char( 120 );
  packName        : abap.char( 1000 );
  payer           : abap.char( 120 );
  payerCat        : zpayer;
  status          : abap.char( 20 );
  poststatus      : abap.char( 10 );
  @Semantics.amount.currencyCode : 'cuky'
  secamt          : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  BedCharge       : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  InvestCharge    : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  pharmacy        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  DocFees         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  implant         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Opcharge        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  EquipCharge     : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  OthCharge       : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  PharConsum      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Phardpco        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  AnnexAmt        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  AdmPackAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Misc            : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  SerPackAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  SrvChg          : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  GstValue        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  PharRfnd        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Disc            : abap.curr(10,2);
  @Semantics.amount.currencyCode : 'cuky'
  Beddisc         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Investdisc      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  pharmacydisc    : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  DocFeesdisc     : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  implantdisc     : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Opdisc          : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Equipdisc       : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Othdisc         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  PharConsumedisc : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  Miscdisc        : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  grossValue      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  fbillValue      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  AfterdNetAmount : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  bfadmpaidAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  advpaidAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  paidAmt         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  bfadmrfndAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  advRfndAmt      : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  RfndAmt         : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  DueAmt          : zamount;
  @Semantics.amount.currencyCode : 'cuky'
  packRate        : zamount;
  mischeck        : abap.char( 5 );
  cuky            : abap.cuky;
  Remarks         : abap.char( 120 );

}
implemented by method
  ZCL_TF_IPD_FBILL_LIST2=>get_data;