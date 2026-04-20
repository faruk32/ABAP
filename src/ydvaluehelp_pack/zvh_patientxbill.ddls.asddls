@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Patient X Bill'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_PatientXBill as select from ZHIMS_I_PHAR_BILL
//association [1] to ZHIMS_I_PATIENT_REG as _patient on $projection.customerid = _patient.customerid
{



    key ZpharBillNo

//    concat_with_space( concat_with_space( _patient.zfname, _patient.zmname, 1 ), _patient.zlname, 1 ) as FullName,

    

}
