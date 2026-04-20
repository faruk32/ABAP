@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for EXT DOCTOR'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_EXT_DOC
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
  //  association [0..*] to I_SupplierPurchasingOrg as _purchaseorg       on $projection.DoctorId = _purchaseorg.Supplier //Siliguri Rollout add on 08.10.2025
  association [0..*] to I_BuPaIdentification as _identificationtyp on $projection.DoctorId = _identificationtyp.BusinessPartner
  association [1]    to I_SupplierCompany    as _del               on $projection.DoctorId = _del.Supplier
{
      @ObjectModel.text.element: ['DoctorName']
      @EndUserText.label: 'Doctor Id'
  key _Supp.Supplier                          as DoctorId,
  key _Supp.PurchasingOrganization,
      @EndUserText.label: 'Doctor Name'
      @ObjectModel.text.element: ['DoctorId']
      _Supp.SupplierName                      as DoctorName,
      @UI.hidden: true
      @EndUserText.label: 'Doctor Group'
      _del.DeletionIndicator,
      _Supp.SupplierAccountGroup              as DoctorGroup,
      /* Associations */
      _identificationtyp.BPIdentificationType as DoctorType,
      _Supp._SupplierAccountGroupText,
      _del,
      _identificationtyp


}
where
      _Supp.SupplierAccountGroup =  'ZEXD'
  and _del.DeletionIndicator     != 'X'
