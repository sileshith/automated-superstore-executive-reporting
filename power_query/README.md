# Power Query definitions

Create the queries in desktop Excel in this order:

1. `pSourceWorkbookPath`
2. `stg_Orders`
3. `dq_OrdersExceptions`
4. `stg_Returns`
5. `stg_People`

Expected worksheet load destinations:

- `stg_Orders` to `tblStgOrders`
- `dq_OrdersExceptions` to `tblDQOrdersExceptions`
- `stg_Returns` to `tblStgReturns`
- `stg_People` to `tblStgPeople`

The M definitions were reviewed against the verified source schema. They are not embedded in the current workbook because the available build environment cannot create Excel's proprietary Data Mashup package.
