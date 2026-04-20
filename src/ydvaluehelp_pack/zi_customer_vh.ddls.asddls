@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_CUSTOMER_VH
  as select from ZHIMS_I_PATIENT_REG
{
  key zpatient_id       as PatientId,
      externalcustomer  as ExternalCustomer,
      customerid        as UHID,
      zfname            as FirstName,
      zmname            as MiddleName,
      zlname            as LastName,
      concatenated_name as FullName,
      zmarital_status   as MatitalStatus,
      zcity             as City,
      zpin_code         as PinCode,
      zps               as PoliceStation
}
