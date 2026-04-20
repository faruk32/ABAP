@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for HOSPITAL DOCTOR'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_HOSPITAL_DOC
  //  as select from I_Supplier
  //  *****************************************************************
  //  location wise fiteration added on 13.10.2025
  //  *****************************************************************
  as select from ZEXT_I_Supplier as _Supp
    inner join   ZC_Userlocation as uloc on uloc.user_cb                       = $session.user
                                         and(
                                           (
                                             uloc.Loc                          = _Supp.PurchasingOrganization
                                           )
                                           or

                                           (
                                             uloc.Loc                          = ''
                                             and(

                                               _Supp.PurchasingOrganization    = 'KL01'
                                               or _Supp.PurchasingOrganization = 'SL01'
                                             )
                                           )
                                         )
  //     **************************************************************
  association [0..*] to I_BuPaIdentification as _identificationtyp on $projection.DoctorId = _identificationtyp.BusinessPartner
  association [1]    to I_SupplierCompany    as _del               on $projection.DoctorId = _del.Supplier

{
      @ObjectModel.text.element: ['DoctorName']
      @EndUserText.label: 'Doctor Id'
      @UI.lineItem: [{ position: 10 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _Supp.Supplier                          as DoctorId,
  key _Supp.PurchasingOrganization            as Location,
      @EndUserText.label: 'Doctor Name'
      @ObjectModel.text.element: ['DoctorId']
      @UI.lineItem: [{ position: 20 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      upper( _Supp.SupplierName )             as DoctorName,
      @UI.lineItem: [{ position: 30 }]
      @EndUserText.label: 'Doctor Group'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //       @UI.hidden: true
      _Supp.SupplierAccountGroup              as DoctorGroup,
      @UI.hidden: true
      _del.DeletionIndicator,
      /* Associations */
      @UI.lineItem: [{ position: 40 }]
      @EndUserText.label: 'Doctor Type'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _identificationtyp.BPIdentificationType as DoctorType,
      _del,
      _Supp._SupplierAccountGroupText,
      _identificationtyp
}
where
      _Supp.SupplierAccountGroup =  'ZIXD'
  and _del.DeletionIndicator     != 'X'
