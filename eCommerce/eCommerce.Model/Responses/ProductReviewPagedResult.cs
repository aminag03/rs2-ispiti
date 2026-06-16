using System;
using System.Collections.Generic;
using System.Text;

namespace eCommerce.Model.Responses
{
    public class ProductReviewPagedResult : PagedResult<ProductReviewResponse>
    {
        public double AverageRating { get; set; }
    }
}
