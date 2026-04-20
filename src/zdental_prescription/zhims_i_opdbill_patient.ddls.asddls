@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for OPD Bill to Patient details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zhims_i_OPDBill_Patient 
as select from zpatient_reg 
/*+[hideWarning] { "IDS": ["CARDINALITY_CHECK"] } */ 
association [0..1] to zopd_bill  as _parent on 
                 zpatient_reg.customerid = _parent.patient_id

{
    key _parent.opd_bill,
    key _parent.payer,
    key _parent.payeruhid,
    _parent.pat_name,
    zpatient_id,
    customerid,
    zage,
    zdob,
    zage_unit,
    zgender
    
}
