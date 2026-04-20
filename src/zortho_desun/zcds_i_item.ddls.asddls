@AbapCatalog.sqlViewName: 'ZITEM1'
@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view for item table'
@Metadata.ignorePropagatedAnnotations: true
define view zcds_i_item as select from zitem_table
{
    key zuid as Zuid,
    key opd_bill as OpdBill,
    key slno as Slno,
    prevdata as Prevdata,
    medcinname as Medcinname,
    route as Route,
    dosage as Dosage,
    value as Value,
    duration as Duration,
    zwhen as Zwhen,
    note as Note
}
