using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers
{
    public class ProductReviewController: BaseCRUDController<ProductReviewResponse, BaseSearchObject, ProductReviewUpsertRequest, ProductReviewUpsertRequest>
    {
        private readonly IProductReviewService _productReviewService;

        public ProductReviewController(IProductReviewService productReviewService) : base(productReviewService)
        {
            _productReviewService = productReviewService;
        }

        [HttpGet("reviews")]
        public async Task<ProductReviewPagedResult> GetReviews([FromQuery] BaseSearchObject? search = null)
        {
            return await _productReviewService.GetAsyncReviews(search ?? new BaseSearchObject());
        }
    }
}
