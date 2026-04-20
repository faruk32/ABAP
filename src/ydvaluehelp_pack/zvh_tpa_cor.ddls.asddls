@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for TPA CORPORATE'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_TPA_COR
  as select from I_Customer_VH
  //  *****************************************************************
  //  Siliguri Rollout location wise fiteration added on 21.10.2025
  //  *****************************************************************
  association [0..1] to ZEXT_I_Customer as _ext_cust on $projection.Customer = _ext_cust.Customer
  association [1]    to ZC_Userlocation as _loc      on _loc.user_cb = $session.user
  //  *****************************************************************
  //  Siliguri Rollout location wise fiteration added on 21.10.2025
  //  *****************************************************************
{
  key Customer,
  key  _ext_cust.Location, // Added on 21.10.2025
      OrganizationBPName1,
      BusinessPartnerName1,
      OrganizationBPName2,
      BusinessPartnerName2,
      Country,
      CityName,
      BPAddrCityName,
      StreetName,
      BPAddrStreetName,
      PostalCode,
      CustomerName,
      BPCustomerName,
      CustomerAccountGroup,
      AuthorizationGroup,
      IsBusinessPurposeCompleted,
      IsCompetitor,
      BusinessPartner,
      BusinessPartnerType,
      DataControllerSet,
      DataController1,
      DataController2,
      DataController3,
      DataController4,
      DataController5,
      DataController6,
      DataController7,
      DataController8,
      DataController9,
      DataController10,
      _ext_cust, // Added on 21.10.2025
      _loc // Added on 21.10.2025
}
where
           CustomerAccountGroup = 'ZTPC'
  //  *****************************************************************
  //  Siliguri Rollout location wise fiteration added on 21.10.2025
  //  *****************************************************************
  and(
    (
           _loc.Location        = _ext_cust.Location
    )
    or(
           _loc.Location        = ''
      and(
           _ext_cust.Location   = 'KOLKATA'
        or _ext_cust.Location   = 'SILIGURI'
      )
    )

  )
//  *****************************************************************
//  Siliguri Rollout location wise fiteration added on 21.10.2025
//  *****************************************************************
