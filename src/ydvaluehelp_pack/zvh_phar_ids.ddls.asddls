@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for pharmacy IDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_PHAR_IDS
  as select from ZHIMS_I_PATIENT_REG
  association [1..*] to ZIPD_ADM_VH  as _IPD on $projection.UHID = _IPD.UHID
                                                and _IPD.dischargeid is null
  association [1..*] to ZOPD_BILL_VH as _OPD on $projection.UHID = _OPD.UHID

{
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          zfname           as PAT_FNAME,
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          zmname           as PAT_MNAME,
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
  key          zlname           as PAT_LNAME,
               @Search.defaultSearchElement: true
               @Search.fuzzinessThreshold: 0.7
               @Search.ranking: #HIGH
               @ObjectModel.text.element: [ 'PAT_FNAME' ]
               @EndUserText.label: 'UHID'

  key          customerid       as UHID,
               @EndUserText.label: 'Registration ID'
  key          zpatient_id      as REG_ID,

               //          @Search.defaultSearchElement: true
               //          @Search.fuzzinessThreshold: 0.7
               //          @Search.ranking: #HIGH
               @EndUserText.label: 'IPD ID'

  key          _IPD.AdmissionId as IPD_ID,
  key          _IPD.dischargeid as dischargeid,
               //          @Search.defaultSearchElement: true
               //          @Search.fuzzinessThreshold: 0.7
               //          @Search.ranking: #HIGH
               @EndUserText.label: 'OPD ID'
  key          _OPD.OPDId       as OPD_ID,
               //          @Search.defaultSearchElement: true
               //          @Search.fuzzinessThreshold: 0.7
               //          @Search.ranking: #HIGH
               @EndUserText.label: 'External ID'
  key          externalcustomer as EXT_ID,
               zloc_detl        as LOCATION,

               _IPD,
               _OPD

}
