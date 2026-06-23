using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;

namespace eCommerce.WebAPI.Controllers
{
    public class ProductDiscountController : BaseCRUDController<ProductDiscountResponse, BaseSearchObject, ProductDiscountUpsertRequest, ProductDiscountUpsertRequest, IProductDiscountService>
    {
        public ProductDiscountController(IProductDiscountService productDiscountService) : base(productDiscountService)
        {
        }
    }
}
