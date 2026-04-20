@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Bill Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZOPD_BILL_VH
  as select from ZHIMS_I_OPD_BILL
{
  key   opd_bill   as OPDId,
  key   payer      as Payer,
  key   payeruhid  as PayerUHID,
        so         as SalesOrder,
        patient_id as UHID,
        scheme     as Scheme,
        ref        as Reference,
        tpa_cor    as TPACorporate,
        pat_src    as PatientSource,
        ext_doctor as ExternalDoctor,
        int_doctor as InternalDoctor,
        either     as Either
        


}
