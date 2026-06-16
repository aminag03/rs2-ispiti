using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;
using Microsoft.AspNetCore.Authorization;

namespace eCommerce.WebAPI.Controllers
{
    [AllowAnonymous]
    public class ProductDiscountController : BaseCRUDController<ProductDiscountResponse, BaseSearchObject, ProductDiscountUpsertRequest, ProductDiscountUpsertRequest>
    {
        public ProductDiscountController(IProductDiscountService productDiscountService) : base(productDiscountService)
        {
        }
    }
}
