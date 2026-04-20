@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for external and internal Doctor'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define view entity ZVH_EXT_HOS_DOC
  //  as select from I_Supplier
  //  *****************************************************************
  //  location wise fiteration added on 10.10.2025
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
  association [*] to I_BuPaIdentification as _identificationtyp on $projection.DoctorId = _identificationtyp.BusinessPartner
  association [1] to I_SupplierCompany    as _del               on $projection.DoctorId = _del.Supplier
{
      @ObjectModel.text.element: ['DoctorName']
      @EndUserText.label: 'Doctor Id'
      @UI.lineItem: [{ position: 10 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key _Supp.Supplier                          as DoctorId,
  key _Supp.PurchasingOrganization,
      @EndUserText.label: 'Doctor Name'
      @ObjectModel.text.element: ['DoctorId']
      @UI.lineItem: [{ position: 20 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      //upper(_Supp.SupplierName )              as DoctorName,
      _Supp.SupplierName                      as DoctorName,
      //      @UI.hidden: true
      @UI.lineItem: [{ position: 30 }]
      @EndUserText.label: 'Doctor Group'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @UI.hidden: true
      _Supp.SupplierAccountGroup              as DoctorGroup,
      _Supp.POBoxDeviatingCityName            as DoctorTypes,
      _Supp.CreationDate,
      //      PurchasingOrganization,
      _del.DeletionIndicator                  as DeletionIndicator,
      /* Associations */
      @EndUserText.label: 'Department'
      @UI.lineItem: [{ position: 40 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      _identificationtyp.BPIdentificationType as DoctorType,
      _del,
      _Supp._SupplierAccountGroupText,
      _identificationtyp
}
where
  (
       _Supp.SupplierAccountGroup = 'ZIXD'
    or _Supp.SupplierAccountGroup = 'ZEXD'
  )
  and  _del.DeletionIndicator     = ''
