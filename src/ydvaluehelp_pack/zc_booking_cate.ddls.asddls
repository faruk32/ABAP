@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of booking category'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_BOOKING_CATE 
  provider contract transactional_query
  as projection on ZI_BOOKING_CATE
{
    key Bookcate
//    _association_name // Make association public
}
