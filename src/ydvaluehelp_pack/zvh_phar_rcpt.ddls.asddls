@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for pharmacy RCPT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PHAR_RCPT as select from ZHIMS_I_PHAR_BILL
association [1] to ZHIMS_I_PATIENT_REG as _PAT on $projection.ZpatientId = _PAT.customerid
{
    key ZpatientId,
    key ZpharBillNo,
    @UI.hidden: true
    key AdmId,
    
    _PAT.zfname as PATFNAME,
    
    _PAT.zmname as PATMNAME,
    _PAT.zlname as PATLNAME,
    
    _PAT.customerid as CustomerId,
    Zdate,
    ZeffDate,
    ZeffTime,
     @UI.hidden: true
    ZmanualBillNo,
     @UI.hidden: true
    CukyField,
     @UI.hidden: true
    @Semantics.amount.currencyCode: 'CukyField'
  
    ZgrossAmt,
    @Semantics.amount.currencyCode: 'CukyField'
     @UI.hidden: true
    ZdiscAmt,
    @Semantics.amount.currencyCode: 'CukyField'
    ZnetAmt,
    /* Associations */

    _PAT
}
