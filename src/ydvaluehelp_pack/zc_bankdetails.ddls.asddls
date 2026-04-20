@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for bank details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_BANKDETAILS provider contract transactional_query
  as projection on ZI_BANKDETAILS
{
    key Bid,
    Bname,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BTYPE', element: 'value_low' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Btype,
    location
//    _association_name // Make association public
}
