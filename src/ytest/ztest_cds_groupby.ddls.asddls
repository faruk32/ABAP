@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'test cds group by'
define view entity ztest_cds_groupby as select from ztest3301
{
    key slno as Slno,
    name as Name
} group by name, slno;
